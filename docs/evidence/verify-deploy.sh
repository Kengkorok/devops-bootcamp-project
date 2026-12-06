#!/usr/bin/env bash
# Sahkan imej yang benar-benar berjalan di web01, dan bandingkan dengan commit main.
#   bash docs/evidence/verify-deploy.sh
set -u

WEB=i-0144168a40c41fc9e
REGION=ap-southeast-1

echo "commit main : $(git rev-parse --short=12 origin/main)"
echo "imej ECR    : $(aws ecr describe-images --region $REGION \
  --repository-name devops-bootcamp/final-project-kengkorok \
  --query 'sort_by(imageDetails,&imagePushedAt)[-1].imageTags[0]' --output text)"

cid=$(aws ssm send-command --region $REGION --instance-ids "$WEB" \
  --document-name AWS-RunShellScript \
  --parameters 'commands=["sudo docker inspect --format {{.Config.Image}} ship"]' \
  --query 'Command.CommandId' --output text)

for i in $(seq 1 20); do
  out=$(aws ssm get-command-invocation --region $REGION --command-id "$cid" \
    --instance-id "$WEB" --query '[Status,StandardOutputContent]' --output text 2>/dev/null)
  case "$out" in
    Success*) echo "container   : ${out#Success*}"; break ;;
    Pending*|InProgress*) sleep 2 ;;
    *) echo "status      : $out"; break ;;
  esac
done
