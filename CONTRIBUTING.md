# Contributing to Formyron Free

Thank you for considering contributing! We appreciate your interest in improving this project.

## Code of Conduct

Be respectful, constructive, and helpful. We're all here to learn and improve together.

## How Can I Contribute?

- **Report bugs** - Found an issue? [Open an issue](https://github.com/formyron/formyron-free/issues)
- **Suggest enhancements** - Have an idea? Share it!
- **Improve documentation** - Help make our docs clearer
- **Write code** - Fix bugs or add features

## Getting Started

1. **Fork the repository** and clone your fork
2. **Set up your environment** - Use the devcontainer (recommended) or follow [SETUP_GUIDE.md](SETUP_GUIDE.md)
3. **Create a feature branch**: `git checkout -b feature/your-feature-name`

## Making Changes

**Before you start:**
1. Check existing issues - Someone might already be working on it
2. For major changes, open an issue first to discuss your approach
3. Keep changes focused - One feature/fix per pull request

**Test your changes:**
- **Terraform**: Run `terraform fmt` and `terraform validate`
- **Databricks bundles**: Run `databricks bundle validate`
- **Shell scripts**: Run `shellcheck scripts/*.sh`
- **Documentation**: Check for broken links and ensure examples work

## Code Standards

- **Terraform**: Run `terraform fmt`, use descriptive variable names, explain "why" not "what"
- **Python**: Follow PEP 8, use type hints, add docstrings for public functions
- **Shell scripts**: Pass `shellcheck`, quote variables (`"$var"`), use `set -e` for error handling
- **Documentation**: Use Markdown, specify language in code blocks, keep it beginner-friendly

## Submitting Changes

**Pull request checklist:**
1. Update relevant documentation
2. Test thoroughly
3. Write clear commit messages (e.g., "Add support for custom VNet address spaces")
4. Fill out the PR template
5. Reference related issues with `Closes #123`

**What to expect:**
- Maintainers will review within 72 hours
- Address feedback promptly
- Once approved, your PR will be merged

## Types of Contributions Welcome

- **Bug fixes**: Create an issue first, then submit a PR with the fix
- **New features**: Open an issue to discuss before implementing
- **Documentation**: Fix typos, clarify sections, add examples
- **Example notebooks**: Real-world use cases with clear explanations
- **Infrastructure**: Maintain backward compatibility, document breaking changes
- **CI/CD**: Improve validation, speed, and error messages

## Questions?

Before opening an issue:
1. Search existing issues
2. Check [README.md](README.md) and [SETUP_GUIDE.md](SETUP_GUIDE.md)
3. Review the FAQ in README

**When creating an issue, include:**
- Clear title and description
- Steps to reproduce
- Environment details (OS, tool versions)
- Relevant logs/errors
- Screenshots (if applicable)

---

**Thank you for contributing!** Every improvement, no matter how small, helps make this project better for everyone.

By contributing, you agree that your contributions will be licensed under the same license as the project.
