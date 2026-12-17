# Retail Store Microservices on Amazon EKS

Source repository for the NT548.R12 DevOps project (microservices source, CI/CD workflows, Terraform IaC, and Ansible automation).

- GitOps repository: https://github.com/hoi3dkhoiche-byte/DevOps-retails-shop-gitops
- Structure: etail-store-sample-app/, .github/workflows/, infra/retail-lab/, nsible/, scripts/, gitops/
"@ | Set-Content -Encoding UTF8 "c:\Users\ADMIN\Desktop\DevOps\README.md"

# Ensure local report/slide/lab files stay ignored
 = Get-Content "c:\Users\ADMIN\Desktop\DevOps\.gitignore" -Raw
foreach ( in @('Bao_cao_*.docx','Bao_cao_*.pdf','Slide_*.pptx','Slide_*.pdf','report_assets/','.archify/','Lab/','~$*')) {
    if ( -notmatch [regex]::Escape()) {
        Add-Content -Encoding UTF8 "c:\Users\ADMIN\Desktop\DevOps\.gitignore" 
    }
}

# 2. Remove AI-generated docs/guides from GITOPS repo
git -C c:\Users\ADMIN\Desktop\DevOps\.ci-tools\gitops-publish rm -r -f -- "docs" "scripts/release/README.md"
if (0 -ne 0) { exit 0 }

# Write minimal clean root README.md for GITOPS repo
@"
# Retail Store GitOps (Argo CD)

GitOps manifests, Helm umbrella charts, platform values, and release descriptors for Amazon EKS (etail-dev and etail-prod).

- Source repository: https://github.com/hoi3dkhoiche-byte/DevOps-retails-shop
