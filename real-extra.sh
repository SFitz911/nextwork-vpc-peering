#!/usr/bin/env bash
# Real-AWS evidence: SSH into the VPC 1 instance (EC2 Instance Connect, throwaway key) and
# ping the VPC 2 instance's PRIVATE IP across the peering connection.
set -u
source "$(dirname "$0")/eic.sh"
OUT=$TF_OUTPUTS
I1=$(aws ec2 describe-instances --filters "Name=tag:Name,Values=Instance - NextWork VPC 1" Name=instance-state-name,Values=running,pending --query 'Reservations[0].Instances[0].InstanceId' --output text)
IP2=$(jq -r '.instance_private_ips.value["2"]' $OUT)
echo "--- peering connection status"
aws ec2 describe-vpc-peering-connections --vpc-peering-connection-ids $(jq -r .peering_id.value $OUT) --query 'VpcPeeringConnections[0].[Status.Code,RequesterVpcInfo.CidrBlock,AccepterVpcInfo.CidrBlock]' --output text
wait_ssh $I1 || exit 1
echo "--- from VPC 1 instance: ping VPC 2 instance private IP $IP2"
eic_ssh $I1 "hostname; ping -c 4 -W 2 $IP2 | tail -2"
