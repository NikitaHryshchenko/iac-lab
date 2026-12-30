set -e
[ -f ~/.ssh/id_ed25519 ] || ssh-keygen -t ed25519 -N "" -f ~/.ssh/id_ed25519
KEY=$(cat ~/.ssh/id_ed25519.pub)
for vm in web1 web2; do
  multipass.exe info $vm >/dev/null 2>&1 ||
    multipass.exe launch 24.04 --name $vm --cpus 1 --memory 1G --disk 8G
  multipass.exe exec $vm -- bash -c "echo '$KEY' >> /home/ubuntu/.ssh/authorized_keys"
done
ip() { multipass.exe info $1 | awk '/IPv4/ {print $2}' | tr -d '\r'; }
cat > ansible/inventory.yml <<INV
---
all:
  children:
    web:
      hosts:
        web1:
          ansible_host: $(ip web1)
        web2:
          ansible_host: $(ip web2)
INV
