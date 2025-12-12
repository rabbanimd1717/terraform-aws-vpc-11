### project names ###
variable "project_name" {
    type = string
}

variable "environment" {
    type = string
    default = "dev"
}

variable "common_tags" {
    type = map 
    default = {}
}


### vpc Variable ###
variable "vpc_cidr" {
    default = "10.0.0.0/16"
    type = string
}

variable "vpc_tags" {
    default = {}
    type = map
}

variable "enable_dns_hostnames" {
    default = true
    type = bool
}

variable "igw_tags" {
    default = {}
    type = map
}

## public subnet ###

variable "public_subnet_cidrs" {
    type = list  
    validation {
    condition     = length(var.public_subnet_cidrs) == 2
    error_message = "please provide 2 valid public subnet cidr"
  }
}

variable "public_subnet_cidr_tags" {
    type = map 
    default = {}
}

### private subnet ###

variable "private_subnet_cidrs" {
    type = list 
    validation {
        condition     = length(var.private_subnet_cidrs) == 2
        error_message = "Please provide 2 valid private subnet cidrs"
    }
}

variable "private_subnet_cidr_tags" {
    type = map 
    default = {}
}

### db subnet ###

variable "db_subnet_cidrs" {
    type = list 
    validation {
        condition     = length(var.db_subnet_cidrs) == 2
        error_message = "Please provide 2 valid db subnet cidrs"
    }
}

variable "db-subnet_cidr_tags" {
    default = {}
    type = map   
}

variable "db-subnet_groups_tags" {
    default = {}
    type = map   
}




### nat ###
variable "nat_gateway_tags" {
    default = {}
    type = map  
}

### route tables ###

variable "public_route_table_tags" {
    default = {}
    type = map  
}

variable "private_route_table_tags" {
    default = {}
    type = map  
}
variable "database_route_table_tags" {
    default = {}
    type = map  
}

###peering ###

variable "is_peering_required" {
    type = bool
    default = false
}

variable "acceptor_vpc" {
    type = string
    default = ""
}

variable "vpc_peering_tags" {
    type = map   
    default = {}
}