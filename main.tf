provider "aws"{
    region = "us-east-1"
}
resource "aws_vpc" "my_vpc"{
    cidr_block ="10.0.0.0/16"
    enable_dns_support = true
    enable_dns_hostnames = true

    tags ={
        Name ="my-coustom-vpc"
    }
}
#2 public subnet 

resource "aws_subnet" "public_1"{
    vpc_id     = aws_vpc.my_vpc.id
    cidr_block    ="10.0.1.0/24"
    map_public_ip_on_launch = true 

    tags ={
        Name="public-subnet-1"

    }
}
#3 proivate subnet 
resource "aws_subnet" "private_1"{
    vpc_id     = aws_vpc.my_vpc.id
    cidr_block ="10.0.10.0/24"
    map_public_ip_on_launch = false

    tags={
        Name ="private-subnet-1"
    }
}
#4 internet gateway 
resource "aws_internet_gateway" "igw"{
    vpc_id = aws_vpc.my_vpc.id

    tags ={
        Name= "my-igw"
    }
}

# 5 Public Route Table (Traffic map pointing to the Internet)
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.my_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = {
    Name = "public-route-table"
  }
}
# 6 Link Public Subnet 1 to the Public Route Table
resource "aws_route_table_association" "public_1_assoc" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public_rt.id
}

#8 Bastion Host Secqurity Group (front door firewall)

resource "aws_security_group" "bastion-sg"{
    name ="bastion-sg"
    description = "Allow SSH from anywhere to Bastion"
    vpc_id = aws_vpc.my_vpc.id



    # inbpound allow ssh port 22 from the internet 

    ingress{
        from_port =22
        to_port =22
        protocol ="tcp"
        cidr_blocks =["0.0.0.0/0"]
}

    #outbound 
    egress{
        from_port =0
        to_port = 0
        protocol ="-1" #-1 means all protools
        cidr_blocks=["0.0.0.0/0"]

    }

}