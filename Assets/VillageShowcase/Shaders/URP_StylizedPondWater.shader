Shader "VillageShowcase/URP_StylizedPondWater"
{
    Properties
    {
        [Header(Water Colors)]
        _ShallowColor ("Shallow Tint", Color) = (0.14, 0.34, 0.36, 1)
        _DeepColor ("Deep Tint", Color) = (0.04, 0.11, 0.19, 1)
        _DepthFalloff ("Depth Absorption", Range(0.2, 6.0)) = 2.1
        _ShoreFeather ("Shoreline Edge Feather (m)", Range(0.02, 0.4)) = 0.12
        _WaterClarity ("Underwater Visibility", Range(0.0, 1.0)) = 0.55

        [Header(Ripples and Normal Map)]
        [NoScaleOffset] _RippleNormalMap ("Ripple Normal Map", 2D) = "bump" {}
        _RippleTiling ("Ripple Tiling", Float) = 3.2
        _RippleStrength ("Ripple Normal Strength", Range(0.0, 1.0)) = 0.24
        _RippleSpeedA ("Ripple Velocity A (XY)", Vector) = (0.028, 0.019, 0, 0)
        _RippleSpeedB ("Ripple Velocity B (XY)", Vector) = (-0.021, 0.031, 0, 0)
        _RefractionStrength ("Refraction Distortion", Range(0.0, 0.04)) = 0.012
        _WaveHeight ("Vertex Wave Amplitude", Range(0.0, 0.05)) = 0.012

        [Header(Reflections and Specular)]
        _Smoothness ("Smoothness", Range(0.5, 0.99)) = 0.94
        _Metallic ("Metallic", Range(0.0, 0.35)) = 0.06
        _FresnelPower ("Fresnel Power", Range(1.0, 6.0)) = 3.5
        _ReflectionBoost ("Reflection Mix Strength", Range(0.2, 1.0)) = 0.85

        [Header(Shoreline Foam)]
        _FoamColor ("Foam Color", Color) = (0.76, 0.82, 0.86, 1)
        _FoamDepth ("Foam Depth (m)", Range(0.02, 0.6)) = 0.18
        _FoamIntensity ("Foam Intensity", Range(0.0, 1.0)) = 0.38
    }

    SubShader
    {
        Tags
        {
            "RenderPipeline" = "UniversalPipeline"
            "RenderType" = "Transparent"
            "Queue" = "Transparent"
        }

        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode" = "UniversalForward" }

            Blend SrcAlpha OneMinusSrcAlpha
            ZWrite Off
            Cull Back

            HLSLPROGRAM
            #pragma target 4.5
            #pragma vertex Vert
            #pragma fragment Frag

            // URP 17.6.0 Forward+ Lighting, Shadows, Reflection Probes & Fog
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
            #pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
            #pragma multi_compile _ EVALUATE_SH_MIXED EVALUATE_SH_VERTEX
            #pragma multi_compile_fragment _ _ADDITIONAL_LIGHT_SHADOWS
            #pragma multi_compile_fragment _ _REFLECTION_PROBE_BLENDING
            #pragma multi_compile_fragment _ _REFLECTION_PROBE_BOX_PROJECTION
            #pragma multi_compile_fragment _ _REFLECTION_PROBE_ATLAS
            #pragma multi_compile_fragment _ REFLECTION_PROBE_ROTATION
            #pragma multi_compile_fragment _ _SHADOWS_SOFT _SHADOWS_SOFT_LOW _SHADOWS_SOFT_MEDIUM _SHADOWS_SOFT_HIGH
            #pragma multi_compile _ _CLUSTER_LIGHT_LOOP
            #pragma multi_compile_fog

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareDepthTexture.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareOpaqueTexture.hlsl"

            TEXTURE2D(_RippleNormalMap);
            SAMPLER(sampler_RippleNormalMap);

            CBUFFER_START(UnityPerMaterial)
                half4 _ShallowColor;
                half4 _DeepColor;
                half _DepthFalloff;
                half _ShoreFeather;
                half _WaterClarity;

                float _RippleTiling;
                half _RippleStrength;
                float4 _RippleSpeedA;
                float4 _RippleSpeedB;
                half _RefractionStrength;
                half _WaveHeight;

                half _Smoothness;
                half _Metallic;
                half _FresnelPower;
                half _ReflectionBoost;

                half4 _FoamColor;
                half _FoamDepth;
                half _FoamIntensity;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS   : NORMAL;
                float4 tangentOS  : TANGENT;
                float2 uv         : TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionCS  : SV_POSITION;
                float3 positionWS  : TEXCOORD0;
                float3 normalWS    : TEXCOORD1;
                float4 tangentWS   : TEXCOORD2;
                float4 screenPos   : TEXCOORD3;
                float  fogFactor   : TEXCOORD4;
                half3  vertexSH    : TEXCOORD5;
            };

            Varyings Vert(Attributes IN)
            {
                Varyings OUT;
                float3 posWS = TransformObjectToWorld(IN.positionOS.xyz);

                // Subtle organic pond surface undulation
                float wave = sin(posWS.x * 1.9 + _Time.y * 1.15) * cos(posWS.z * 1.7 - _Time.y * 0.95);
                posWS.y += wave * _WaveHeight;

                OUT.positionWS = posWS;
                OUT.positionCS = TransformWorldToHClip(posWS);

                VertexNormalInputs nrm = GetVertexNormalInputs(IN.normalOS, IN.tangentOS);
                OUT.normalWS = nrm.normalWS;
                OUT.tangentWS = float4(nrm.tangentWS, IN.tangentOS.w * GetOddNegativeScale());
                OUT.screenPos = ComputeScreenPos(OUT.positionCS);
                OUT.fogFactor = ComputeFogFactor(OUT.positionCS.z);
                OUT.vertexSH = SampleSHVertex(OUT.normalWS);
                return OUT;
            }

            half4 Frag(Varyings IN) : SV_Target
            {
                float2 screenUV = IN.screenPos.xy / IN.screenPos.w;
                float3 viewDirWS = GetWorldSpaceNormalizeViewDir(IN.positionWS);

                // Dual-scrolling world-space ripple normal map
                float2 uvA = IN.positionWS.xz * (_RippleTiling * 0.1) + _Time.y * _RippleSpeedA.xy;
                float2 uvB = IN.positionWS.xz * (_RippleTiling * 0.145) + _Time.y * _RippleSpeedB.xy;
                half3 nA = UnpackNormalScale(SAMPLE_TEXTURE2D(_RippleNormalMap, sampler_RippleNormalMap, uvA), _RippleStrength);
                half3 nB = UnpackNormalScale(SAMPLE_TEXTURE2D(_RippleNormalMap, sampler_RippleNormalMap, uvB), _RippleStrength * 0.85h);
                half3 normalTS = normalize(half3(nA.xy + nB.xy, nA.z * nB.z));

                float3 bitangentWS = cross(IN.normalWS, IN.tangentWS.xyz) * IN.tangentWS.w;
                half3 normalWS = normalize(TransformTangentToWorld(normalTS, half3x3(IN.tangentWS.xyz, bitangentWS, IN.normalWS)));

                // Depth-based shoreline transition
                float rawDepth = SampleSceneDepth(screenUV);
                float sceneEyeDepth = LinearEyeDepth(rawDepth, _ZBufferParams);
                float surfaceEyeDepth = LinearEyeDepth(IN.positionCS.z, _ZBufferParams);
                float waterDepth = max(0.0, sceneEyeDepth - surfaceEyeDepth);

                half depthT = saturate(1.0h - exp(-waterDepth * _DepthFalloff));
                half shoreAlpha = saturate(waterDepth / max(0.001h, _ShoreFeather));

                // Subtle refracted underwater bed color (only sample underwater pixels to avoid foreground bleed)
                float2 refractUV = saturate(screenUV + normalTS.xy * (_RefractionStrength * saturate(waterDepth * 1.5)));
                float refractSceneEye = LinearEyeDepth(SampleSceneDepth(refractUV), _ZBufferParams);
                if (refractSceneEye < surfaceEyeDepth)
                {
                    refractUV = screenUV;
                }
                half3 underwaterColor = SampleSceneColor(refractUV);

                // Shallow-to-deep stylized water body tint
                half3 waterTint = lerp(_ShallowColor.rgb, _DeepColor.rgb, depthT);
                half bedVisibility = _WaterClarity * (1.0h - depthT * 0.82h);
                half3 refractedWater = lerp(waterTint, underwaterColor * lerp(half3(1, 1, 1), _ShallowColor.rgb * 2.0h, 0.45h), bedVisibility);

                // Subtle animated shoreline foam
                half ripplePattern = saturate(0.5h + (nA.x - nB.y) * 2.2h);
                half foamEdge = 1.0h - saturate(waterDepth / max(0.001h, _FoamDepth));
                half foamMask = smoothstep(0.28h, 0.78h, foamEdge + (ripplePattern - 0.5h) * 0.35h) * foamEdge * _FoamIntensity;

                // Populate URP InputData & SurfaceData for real Forward+ PBR lighting + Reflection Probes!
                InputData inputData = (InputData)0;
                inputData.positionWS = IN.positionWS;
                inputData.normalWS = normalWS;
                inputData.viewDirectionWS = viewDirWS;
                inputData.shadowCoord = TransformWorldToShadowCoord(IN.positionWS);
                inputData.fogCoord = IN.fogFactor;
                inputData.bakedGI = SAMPLE_GI(0, IN.vertexSH, normalWS);
                inputData.normalizedScreenSpaceUV = GetNormalizedScreenSpaceUV(IN.positionCS);
                inputData.shadowMask = half4(1, 1, 1, 1);

                SurfaceData surfaceData = (SurfaceData)0;
                surfaceData.albedo = lerp(waterTint, _FoamColor.rgb, foamMask);
                surfaceData.specular = half3(0.5h, 0.5h, 0.5h);
                surfaceData.metallic = _Metallic * (1.0h - foamMask);
                surfaceData.smoothness = lerp(_Smoothness, 0.25h, foamMask);
                surfaceData.normalTS = normalTS;
                surfaceData.emission = half3(0, 0, 0);
                surfaceData.occlusion = 1.0h;
                surfaceData.alpha = 1.0h;

                half4 pbrColor = UniversalFragmentPBR(inputData, surfaceData);

                // Physically-inspired Fresnel blend between refracted pond bed and Lit reflective surface
                half ndotv = saturate(dot(normalWS, viewDirWS));
                half fresnel = pow(1.0h - ndotv, _FresnelPower);
                half surfaceMix = saturate(lerp(0.32h, 0.92h, fresnel) * _ReflectionBoost + depthT * 0.35h + foamMask * 0.65h);

                half3 finalRgb = lerp(refractedWater, pbrColor.rgb, surfaceMix);
                finalRgb = MixFog(finalRgb, IN.fogFactor);

                return half4(finalRgb, shoreAlpha);
            }
            ENDHLSL
        }
    }
    FallBack Off
}
