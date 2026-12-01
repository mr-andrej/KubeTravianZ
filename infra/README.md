# Infra: AWS foundation + Kubernetes (Ansible)

Everything here runs inside a container so the tooling is identical on every
machine (Ansible does not run natively on Windows Git Bash).

## One-time setup

```bash
# 1. Credentials (IAM user kubetravianz-admin, region eu-west-3)
aws configure --profile kubetravianz

# 2. The admin user needs the policy in aws/policies/kubetravianz-admin.json
#    (attach once via console; a user cannot grant permissions to itself).

# 3. Set your current public IP for SSH/api access in
#    aws/group_vars/all.yml (admin_cidr: "x.x.x.x/32"). The playbook
#    refuses to run with 0.0.0.0/0.
```

## One-command runs (Windows)

```powershell
.\scripts\aws-up.ps1              # provision everything
.\scripts\aws-up.ps1 -Rebuild     # also rebuild the ansible image
.\scripts\aws-up.ps1 -Teardown    # destroy everything (confirmation prompt)
```

## Manual runs (equivalent)

## Build the foundation

```bash
docker run --rm -it \
  -v "$PWD/infra:/work" \
  -v "$HOME/.aws:/root/.aws:ro" \
  -v "$HOME/.ssh:/root/.ssh" \
  -e AWS_PROFILE=kubetravianz \
  -w /work --entrypoint sh \
  kubetravianz-ansible -c "cp ansible.cfg /tmp/ansible.cfg && ANSIBLE_CONFIG=/tmp/ansible.cfg ansible-playbook aws/site.yml"
```

(The `cp` dance: Windows mounts are world-writable, and Ansible ignores
ansible.cfg in world-writable dirs.)

Creates: VPC + 3 subnets (one per AZ), default-deny security groups,
IAM node role/profile, EC2 key pair (private key saved to
`~/.ssh/kubetravianz.pem`), 3x t4g.medium (cp-1 + 2 workers), 2 Elastic IPs,
EFS, S3 backup bucket, DLM snapshot policy.

Re-running converges; it never duplicates.

## Tear down (rehearse this!)

```bash
docker run --rm -it \
  -v "$PWD/infra:/work" -v "$HOME/.aws:/root/.aws:ro" \
  -e AWS_PROFILE=kubetravianz -w /work --entrypoint sh \
  kubetravianz-ansible -c "cp ansible.cfg /tmp/ansible.cfg && ANSIBLE_CONFIG=/tmp/ansible.cfg ansible-playbook aws/teardown.yml -e confirm_teardown=yes"
```

## Next

`infra/kubespray/` (cluster install) reads the EC2 instances via the
aws_ec2 dynamic inventory plugin keyed on the `Role` tag.
