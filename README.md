# Mini AWS Cloud Network & Troubleshooting Lab

A production-grade, multi-subnet AWS VPC architecture built with Terraform, featuring a Public-Front / Private-Back network topology with Bastion Host jump box, isolated Private Web Server, and systematic cloud support troubleshooting drills.

---

## 🏛️ Network Architecture

```mermaid
graph TD
    User["💻 Internet / Workstation"]
    
    subgraph VPC ["AWS VPC (10.0.0.0/16)"]
        subgraph PublicSubnets ["Public Subnet (Outside-Facing: 10.0.1.0/24)"]
            IGW["🌐 Internet Gateway (igw)"]
            Bastion["🚪 Bastion Host (t3.micro)<br/>SG: bastion-sg (Port 22 SSH from anywhere)"]
        end
        
        subgraph PrivateSubnets ["Private Subnet (Inside-Facing: 10.0.10.0/24)"]
            WebServer["🖥️ Private Web Server (t3.micro)<br/>SG: webserver-sg (Port 22 & 80 from Bastion SG ONLY)"]
        end
    end
    
    User -->|SSH Port 22| IGW
    IGW --> Bastion
    Bastion -->|SSH Port 22 / HTTP Port 80| WebServer
    
    style PublicSubnets fill:#e1f5fe,stroke:#0288d1,stroke-width:2px
    style PrivateSubnets fill:#fff3e0,stroke:#f57c00,stroke-width:2px
    style Bastion fill:#c8e6c9,stroke:#388e3c,stroke-width:2px
    style WebServer fill:#ffcdd2,stroke:#d32f2f,stroke-width:2px