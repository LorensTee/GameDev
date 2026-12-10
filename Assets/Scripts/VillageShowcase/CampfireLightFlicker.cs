using UnityEngine;

namespace VillageShowcase
{
    /// <summary>
    /// Subtle, deterministic Perlin-noise flicker for campfire and fireplace point lights.
    /// Keeps movement and intensity variations restrained so shadows remain pleasant and readable.
    /// </summary>
    [DisallowMultipleComponent]
    public sealed class CampfireLightFlicker : MonoBehaviour
    {
        [SerializeField] private Light targetLight;
        [SerializeField] private float baseIntensity = 5.0f;
        [SerializeField] private float intensityAmplitude = 0.65f;
        [SerializeField] private float flickerSpeed = 4.2f;
        [SerializeField] private float positionJitterRadius = 0.035f;
        [SerializeField] private float seedOffset = 13.7f;

        private Vector3 _baseLocalPosition;
        private bool _initialized;

        private void Awake()
        {
            if (targetLight == null)
            {
                targetLight = GetComponent<Light>();
            }

            _baseLocalPosition = transform.localPosition;
            if (targetLight != null && baseIntensity <= 0f)
            {
                baseIntensity = targetLight.intensity;
            }
            _initialized = true;
        }

        private void OnEnable()
        {
            if (!_initialized)
            {
                _baseLocalPosition = transform.localPosition;
                _initialized = true;
            }
        }

        private void Update()
        {
            if (targetLight == null)
            {
                return;
            }

            float t = Time.time * flickerSpeed + seedOffset;
            float n1 = Mathf.PerlinNoise(t, seedOffset);
            float n2 = Mathf.PerlinNoise(t * 2.13f, seedOffset + 7.31f);
            float combined = (n1 * 0.65f + n2 * 0.35f) * 2f - 1f;

            targetLight.intensity = Mathf.Max(0.1f, baseIntensity + combined * intensityAmplitude);

            if (positionJitterRadius > 0f)
            {
                float ox = (Mathf.PerlinNoise(t * 1.4f, seedOffset + 19.1f) - 0.5f) * 2f * positionJitterRadius;
                float oy = (Mathf.PerlinNoise(t * 1.7f, seedOffset + 31.7f) - 0.5f) * 2f * (positionJitterRadius * 0.6f);
                float oz = (Mathf.PerlinNoise(t * 1.3f, seedOffset + 47.3f) - 0.5f) * 2f * positionJitterRadius;
                transform.localPosition = _baseLocalPosition + new Vector3(ox, oy, oz);
            }
        }

        public void Configure(Light lightRef, float intensity, float amplitude, float speed, float jitter, float seed)
        {
            targetLight = lightRef;
            baseIntensity = intensity;
            intensityAmplitude = amplitude;
            flickerSpeed = speed;
            positionJitterRadius = jitter;
            seedOffset = seed;
            _baseLocalPosition = transform.localPosition;
            _initialized = true;
        }
    }
}
