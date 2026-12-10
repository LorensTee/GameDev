using UnityEngine;

namespace VillageShowcase
{
    /// <summary>
    /// Fallback recovery trigger placed below the terrain so if a character ever
    /// escapes the playable bounds vertically, they are returned safely to spawn.
    /// </summary>
    [RequireComponent(typeof(Collider))]
    public class FallRecoveryTrigger : MonoBehaviour
    {
        [SerializeField] private Vector3 respawnPosition = new Vector3(0f, 4.15f, -24.5f);
        [SerializeField] private float respawnYaw = 0f;

        private void OnTriggerEnter(Collider other)
        {
            if (other == null) return;

            var cc = other.GetComponent<CharacterController>();
            if (cc == null) cc = other.GetComponentInParent<CharacterController>();
            if (cc == null) return;

            bool wasEnabled = cc.enabled;
            cc.enabled = false;
            cc.transform.SetPositionAndRotation(respawnPosition, Quaternion.Euler(0f, respawnYaw, 0f));
            cc.enabled = wasEnabled;
        }
    }
}
