# AWS Cloud Infrastructure Incident Log & Support Ticket Portfolio

> **Engineer**: AWS Technical Support & Cloud Infrastructure Engineer  
> **Environment**: Custom AWS VPC (`my-custom-vpc`), Public & Private Subnets, Bastion Host & Private Web Server  
> **Purpose**: Systematic troubleshooting log documenting 5 real-world cloud infrastructure failure modes, diagnostic methodology, root cause analysis (RCA), and remediation steps.

---

## 📌 Incident Summary Dashboard

| Ticket ID | Category | Severity | Symptom | Primary Root Cause | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **INC-1001** | Security Group | High | `ssh: connect to host 10.0.10.x port 22: Connection timed out` | Inbound SSH rule missing on `webserver_sg` | Resolved |
| **INC-1002** | VPC Routing | Critical | `ssh: connect to host <Bastion_IP>: Network is unreachable` | Public Route Table missing IGW route | Pending |
| **INC-1003** | Network ACL | High | `nc -v -z 10.0.10.x 80` timed out | NACL blocking return ephemeral ports | Pending |
| **INC-1004** | SSH Auth | Medium | `Permission denied (publickey)` | Key file permission `0777` & fingerprint mismatch | Pending |
| **INC-1005** | VPC Architecture | High | Web Server exposed directly to Internet | Instance deployed in Public Subnet with Public IP | Pending |

---

## 🎫 Ticket INC-1001: Security Group Port Inbound Blockage

### Issue Overview
* **Incident ID**: INC-1001
* **Severity**: High (Sev-2)
* **Reported Symptom**: Administrator connected to Bastion Host successfully, but attempts to SSH or connect to the private Web Server (`10.0.10.x`) hung indefinitely and timed out.

### Diagnostic Timeline & Analysis

```bash
# Step 1: Attempt direct connection from Bastion to Web Server
[ec2-user@bastion ~]$ ssh -v ec2-user@10.0.10.x
debug1: Connecting to 10.0.10.x [10.0.10.x] port 22.
debug1: connect to address 10.0.10.x port 22: Connection timed out
ssh: connect to host 10.0.10.x port 22: Connection timed out

# Step 2: Layer 4 Transport Probe using netcat (nc)
[ec2-user@bastion ~]$ nc -zv -w 5 10.0.10.x 22
Ncat: TIMEOUT.

# Step 3: Query AWS Security Group rules via AWS CLI
$ aws ec2 describe-security-groups --group-names webserver-sg \
  --query "SecurityGroups[*].IpPermissions"
[] # Result: Empty array - Inbound SSH rule missing! 


---

## 🎫 Ticket INC-1002: Public Route Table Missing IGW Route

### Issue Overview
* **Incident ID**: INC-1002
* **Severity**: Critical (Sev-1)
* **Reported Symptom**: Remote administrator cannot SSH into the Bastion Host public IP (`54.210.12.34`). Ping and TCP connections fail instantly with `Network is unreachable`.

### Diagnostic Timeline & Analysis

```bash
# Step 1: Ping & Traceroute from local machine
$ ping 54.210.12.34
PING 54.210.12.34 (54.210.12.34): 56 data bytes
Request timeout for icmp_seq 0

$ ssh -v -i lab-key.pem ec2-user@54.210.12.34
OpenSSH_9.0p1
debug1: Connecting to 54.210.12.34 [54.210.12.34] port 22.
debug1: connect to address 54.210.12.34 port 22: Operation timed out

# Step 2: Audit Subnet Route Table via AWS CLI
$ aws ec2 describe-route-tables --route-table-ids rtb-public \
  --query "RouteTables[*].Routes"
[
    {
        "DestinationCidrBlock": "10.0.0.0/16",
        "GatewayId": "local",
        "State": "active"
    }
]
# Result: Only local VPC route exists! Default 0.0.0.0/0 IGW route is missing!