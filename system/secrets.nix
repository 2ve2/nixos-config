_:

# Decrypt secrets/*.yaml with the user's age key at activation. Decrypted files
# live in /run/secrets (memory only). The private key is never in Git or the store.
{
  sops.age.keyFile = "/home/lord2ve/.config/sops/age/keys.txt";
  # Use only the age key above, not the SSH host keys.
  sops.age.sshKeyPaths = [ ];
  sops.gnupg.sshKeyPaths = [ ];
  # A real systemd unit orders decryption after the home directory is available.
  sops.useSystemdActivation = true;

  # Harmless smoke test: `cat /run/secrets/test` prints hello-from-sops.
  sops.secrets.test = {
    sopsFile = ../secrets/test.yaml;
    owner = "lord2ve";
  };
}
