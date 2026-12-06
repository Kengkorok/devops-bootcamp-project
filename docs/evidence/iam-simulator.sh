#!/usr/bin/env bash
# Bukti IAM least privilege — jalankan dari akar repo:
#   bash docs/evidence/iam-simulator.sh
set -u

ACCOUNT=643254130249
REGION=ap-southeast-1
ROLE_PREFIX="arn:aws:iam::${ACCOUNT}:role"
REPO="arn:aws:ecr:${REGION}:${ACCOUNT}:repository/devops-bootcamp/final-project-kengkorok"

printf '%-30s %-26s %s\n' "ROLE" "ACTION" "KEPUTUSAN"
printf '%-30s %-26s %s\n' "----" "------" "---------"

check() {
  local role=$1 action=$2 resource=$3
  local decision
  decision=$(aws iam simulate-principal-policy \
    --policy-source-arn "${ROLE_PREFIX}/${role}" \
    --action-names "${action}" \
    --resource-arns "${resource}" \
    --query 'EvaluationResults[0].EvalDecision' \
    --output text 2>&1)
  printf '%-30s %-26s %s\n' "${role}" "${action}" "${decision}"
}

check devops-web-ssm-role        ecr:PutImage              "${REPO}"
check devops-web-ssm-role        ecr:BatchGetImage         "${REPO}"
check devops-monitoring-ssm-role ecr:GetAuthorizationToken "*"
check devops-monitoring-ssm-role ecr:BatchGetImage         "${REPO}"
check devops-controller-ssm-role ecr:GetAuthorizationToken "*"
check devops-controller-ssm-role ecr:PutImage              "${REPO}"
check devops-ci-publisher        ecr:PutImage              "${REPO}"
check devops-ci-publisher        iam:CreateUser            "*"
