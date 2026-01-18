# Security Policy

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 1.x.x   | :white_check_mark: |

## Reporting a Vulnerability

We take security seriously. If you discover a security vulnerability in Formyron Free, please report it responsibly.

### How to Report

1. **Do not** open a public GitHub issue for security vulnerabilities
2. Email security concerns to the maintainer via [GitHub](https://github.com/dhedderich)
3. Or use [GitHub's private vulnerability reporting](https://github.com/formyron/formyron-free/security/advisories/new)

### What to Include

- Description of the vulnerability
- Steps to reproduce
- Potential impact
- Suggested fix (if any)

### Response Timeline

- **Initial response**: Within 72 hours
- **Status update**: Within 7 days
- **Resolution target**: Within 30 days for critical issues

### Scope

This security policy covers:
- Terraform configurations in `/infra/terraform/`
- Databricks Asset Bundles in `/databricks/bundles/`
- Deployment scripts in `/scripts/`
- CI/CD workflows in `.github/workflows/`

### Out of Scope

- Vulnerabilities in third-party dependencies (Azure, Databricks, Terraform providers)
- Issues requiring physical access to deployed infrastructure
- Social engineering attacks

## Security Best Practices

When using Formyron Free:

1. **Never commit secrets** - Use environment variables or secret managers
2. **Review Terraform plans** - Always review `terraform plan` output before applying
3. **Use managed identity** - The default configuration uses managed identity for secure access
4. **Rotate tokens regularly** - If using personal access tokens, rotate them periodically
5. **Limit network access** - Review and customize NSG rules for your environment

## Acknowledgments

We appreciate responsible disclosure and will acknowledge security researchers who report valid vulnerabilities (with their permission).
