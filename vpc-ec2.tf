provider "aws" {
  region = "us-east-1"
}

resource "aws_instance" "Demo-EC2" {
    ami = "ami-0de716d6197524dd9"
    instance_type = "t2.micro"
    key_name = "CleversafePEM"
    //security_groups = [ "softlayer-sg" ]
    vpc_security_group_ids = [aws_security_group.softlayer-sg.id]
    subnet_id = aws_subnet.softlayer-public-subnet-01.id 
for_each = toset(["Jenkins-master", "Build-slave", "Ansible"])
   tags = {
     Name = "${each.key}"
   }
}

resource "aws_security_group" "softlayer-sg" {
  name        = "softlayer-sg"
  description = "SSH Access"
  vpc_id = aws_vpc.softlayer-vpc.id 
  
  ingress {
    description      = "SHH access"
    from_port        = 22
    to_port          = 22
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
    }

    ingress {
    description      = "Jenkins port"
    from_port        = 8080
    to_port          = 8080
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
    }

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  tags = {
    Name = "ssh-prot"

  }
}

resource "aws_vpc" "softlayer-vpc" {
  cidr_block = "10.1.0.0/16"
  tags = {
    Name = "softlayer-vpc"
  }
  
}

resource "aws_subnet" "softlayer-public-subnet-01" {
  vpc_id = aws_vpc.softlayer-vpc.id
  cidr_block = "10.1.1.0/24"
  map_public_ip_on_launch = "true"
  availability_zone = "us-east-1a"
  tags = {
    Name = "softlayer-public-subnet-01"
  }
}

resource "aws_subnet" "softlayer-public-subnet-02" {
  vpc_id = aws_vpc.softlayer-vpc.id
  cidr_block = "10.1.2.0/24"
  map_public_ip_on_launch = "true"
  availability_zone = "us-east-1b"
  tags = {
    Name = "softlayer-public-subnett-02"
  }
}

resource "aws_subnet" "softlayer-private-subnet" {
  vpc_id = aws_vpc.softlayer-vpc.id
  cidr_block = "10.1.3.0/24"
  availability_zone = "us-east-1c"
  tags = {
    Name = "softlayer-private-subenet"
  }
}

resource "aws_internet_gateway" "softlayer-igw" {
  vpc_id = aws_vpc.softlayer-vpc.id 
  tags = {
    Name = "softlayer-igw"
  } 
}

resource "aws_route_table" "softlayer-public-rt" {
  vpc_id = aws_vpc.softlayer-vpc.id 
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.softlayer-igw.id 
  }
  tags = {
    Name = "softlayer-pub-rt"
  }
}

resource "aws_route_table" "softlayer-private-rt" {
  vpc_id = aws_vpc.softlayer-vpc.id 
  route {
    cidr_block = "0.0.0.0/0"
    nat_gateway_id         = aws_nat_gateway.nat.id
  }
  
  tags = {
    Name = "softlayer-pvt-rt"
  }

}

resource "aws_route_table_association" "softlayer-rta-public-subnet-01" {
  subnet_id = aws_subnet.softlayer-public-subnet-01.id
  route_table_id = aws_route_table.softlayer-public-rt.id   
}

resource "aws_route_table_association" "softlayer-rta-public-subnet-02" {
  subnet_id = aws_subnet.softlayer-public-subnet-02.id 
  route_table_id = aws_route_table.softlayer-public-rt.id   
}

resource "aws_route_table_association" "softlayer-rta-private-subnet" {
  subnet_id = aws_subnet.softlayer-private-subnet.id
  route_table_id = aws_route_table.softlayer-private-rt.id   
}

#  Allocate an Elastic IP for the NAT Gateway
resource "aws_eip" "nat_eip" {
  domain = "vpc"
}

# Create the NAT Gateway
resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id = aws_subnet.softlayer-public-subnet-01.id
}
