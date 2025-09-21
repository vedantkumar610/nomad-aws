#!/bin/bash
set -eux

# Variables passed from Terraform
NOMAD_ROLE="${role}"
CLUSTER_NAME="${cluster_name}"
SERVER_COUNT="${server_count}"
NOMAD_VERSION="1.7.0" # Use a recent version

# Install Nomad
sudo apt-get update
sudo apt-get install -y curl unzip
curl -sL https://releases.hashicorp.com/nomad/${NOMAD_VERSION}/nomad_${NOMAD_VERSION}_linux_amd64.zip -o nomad.zip
unzip nomad.zip
sudo mv nomad /usr/local/bin/
sudo chmod +x /usr/local/bin/nomad

# Generate TLS certificates (for testing)
# In a production environment, you would use a proper CA like Vault.
mkdir -p /etc/nomad.d/tls
cd /etc/nomad.d/tls
/usr/local/bin/cfssl print-defaults csr | /usr/local/bin/cfssl gencert -initca - | /usr/local/bin/cfssljson -bare ca
echo '{"CN":"server.global.nomad","hosts":["localhost","127.0.0.1"],"key":{"algo":"rsa","size":2048}}' | /usr/local/bin/cfssl gencert -ca=ca.pem -ca-key=ca-key.pem - | /usr/local/bin/cfssljson -bare server
echo '{"CN":"client.global.nomad","hosts":["localhost","127.0.0.1"],"key":{"algo":"rsa","size":2048}}' | /usr/local/bin/cfssl gencert -ca=ca.pem -ca-key=ca-key.pem - | /usr/local/bin/cfssljson -bare client

# Configure Nomad agent
sudo mkdir -p /etc/nomad.d
sudo chown -R nomad:nomad /etc/nomad.d
sudo chmod 755 /etc/nomad.d

cat <<EOF | sudo tee /etc/nomad.d/nomad.hcl
datacenter = "dc1"
data_dir = "/opt/nomad/data"

tls {
  http = true
  rpc  = true
  ca_file = "/etc/nomad.d/tls/ca.pem"
  cert_file = "/etc/nomad.d/tls/${NOMAD_ROLE}.pem"
  key_file = "/etc/nomad.d/tls/${NOMAD_ROLE}-key.pem"
}

acl {
  enabled = true
}

server {
  enabled = ${NOMAD_ROLE == "server"}
  bootstrap_expect = ${SERVER_COUNT}
}

client {
  enabled = ${NOMAD_ROLE == "client"}
  host_volume "data" {
    path = "/var/lib/nomad"
  }
}
EOF

# Create the service file
cat <<EOF | sudo tee /etc/systemd/system/nomad.service
[Unit]
Description=Nomad
Documentation=https://nomadproject.io/docs
[Service]
ExecStart=/usr/local/bin/nomad agent -config=/etc/nomad.d/nomad.hcl
[Install]
WantedBy=multi-user.target
EOF

# Start the Nomad service
sudo systemctl daemon-reload
sudo systemctl enable nomad
sudo systemctl start nomad

# Wait for the first server to become ready and bootstrap ACLs
if [[ "${NOMAD_ROLE}" == "server" && $(hostname | grep "ip-.*-1$") ]]; then
    sleep 30
    TOKEN=$(nomad acl bootstrap)
    BOOTSTRAP_TOKEN=$(echo "$TOKEN" | awk '/Secret ID:/{print $3}')
    aws ssm put-parameter --name "/nomad/${CLUSTER_NAME}/bootstrap_token" --value "$BOOTSTRAP_TOKEN" --type "SecureString" --overwrite
fi