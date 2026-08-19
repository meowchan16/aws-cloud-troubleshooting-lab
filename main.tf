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

resource "aws_security_group" "bastion_sg"{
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
    tags ={
        Name = "basiton-sg"
    }

}

#9 private web server sequrity group 
resource "aws_security_group" "webserver_sg" {
    name = "webserver_sg"
    description = "Allow SSH and HTTP ONLY from Bastion Security Group"
    vpc_id =aws_vpc.my_vpc.id
    
    # 👈 THIS IS WHERE IT SITS:
  ingress {
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion_sg.id]
  }


    #inbound ssh 
    ingress {
        from_port = 22
        to_port =22
        protocol="tcp"
        security_groups = [aws_security_group.bastion_sg.id]

    }
    #inbound http 
     ingress{
        from_port =80 
        to_port = 80
        protocol ="tcp"
        security_groups =[aws_security_group.bastion_sg.id]

    }
   
    #outbound 
    egress{
        from_port =0
        to_port = 0
        protocol ="-1"
        cidr_blocks =["0.0.0.0/0"]
    }
    tags ={
        Name ="webserver-sg"
    }
}

#10 fetch the lastest amazon linux 

data "aws_ami" "amazon_linux"{
    most_recent = true 
    owners =["amazon"]

    filter {
        name ="name"
        values = ["al2023-ami-2023.*-x86_64"]

    }
}
#11 public subnet 

resource "aws_instance" "bastion" {
    ami = data.aws_ami.amazon_linux.id
    instance_type ="t3.micro"
    subnet_id = aws_subnet.public_1.id
    vpc_security_group_ids =[aws_security_group.bastion_sg.id]
    associate_public_ip_address = true

    tags ={
        Name ="bastion=host"
    }
}

#12 private web server 
resource "aws_instance" "web_server"{
    ami = data.aws_ami.amazon_linux.id
    instance_type ="t3.micro"
    subnet_id =aws_subnet.private_1.id
    vpc_security_group_ids      = [aws_security_group.webserver_sg.id]
    associate_public_ip_address = false

    user_data =<<-EOF
    #!/bin/bash
    dnf update -y
    dnf install -y nginx
    systemctl enable ngnix 
    systemctl start mgnix 
    echo "<h1>Welcome to Private Web Server (VPC Lab)</h1>" >/usr/share/nginx/html/index.html
    EOF

    tags = {
        Name = "private-web-server"
    }


}

