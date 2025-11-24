# Project Development Guidelines for Claude Code

This file contains coding standards, conventions, and workflows for this project. Claude Code must follow these guidelines when making any code changes.

## 1. Development Philosophy

### Core Principles
- **Accuracy**: Implement only what the user explicitly requests. Don't invent features or make assumptions.
- **Minimalism**: Do only what is needed now. Don't anticipate future requirements or potential problems.
- **Simplicity**: Keep code straightforward and easy to understand. Avoid over-engineering.

## 2. Code Architecture & Style

### Module Design
- Each module (file) should have a single, clear responsibility
- Avoid circular dependencies between modules

### Naming Conventions
- Modules: `snake_case.py`
- Classes: `PascalCase`
- Functions/variables: `snake_case`
- Constants: `UPPER_SNAKE_CASE`
- Private members: `_leading_underscore`

### Constants
Define at module level immediately after imports:
```python
# Good
from typing import Dict
import requests

API_BASE_URL = "https://api.example.com"
REQUEST_TIMEOUT = 30
MAX_RETRIES = 3

def fetch_data():
    response = requests.get(API_BASE_URL, timeout=REQUEST_TIMEOUT)
```

Use constants for:
- API URLs and endpoints
- Timeouts and retry limits
- Display thresholds and limits
- File paths and directory names
- Magic numbers that may change

Don't use constants for:
- Business logic values that are inherent to the domain
- Enum values (use actual enums)
- Values from configuration files or environment variables

### Code Quality Guidelines
- Use type hints for all function signatures
- Write docstrings for public functions and classes
- Return early from functions to reduce nesting
- Avoid global variables and mutable global state
- Follow PEP 8 style guidelines
- Use google python styleguide for overall code quality guidelines

### Code Should Be Readable Top-to-Bottom
Order code in each file:
1. Imports (standard library, third-party, local)
2. Constants
3. Helper functions (if any)
4. Main classes/functions
5. Entry point (if applicable)

### Error Handling
- Use exceptions for errors, never return codes
- Catch specific exceptions, not bare `except:`
- Keep try blocks minimal—only code that may raise exceptions
- Don't use try/except for control flow

```python
# Good - minimal try block
try:
    data = fetch_api_data(url)
except RequestException as e:
    logger.error(f"Failed to fetch data: {e}")
    raise

# Bad - too much in try block
try:
    data = fetch_api_data(url)
    processed = process_data(data)
    result = calculate_metrics(processed)
    save_to_database(result)
except Exception:
    logger.error("Something went wrong")
```

### Logging vs User Output
- **Library/business logic**: Use Python `logging` module for debug info and errors
- **User-facing modules** (e.g., CLI): Use framework-specific output (e.g., `typer.echo`)
- Principle: Logging is for developers, output is for users

### Code Comments
- Use comments to explain "why" something is done, not "what" it does
- Avoid obvious comments that repeat the code
- Use inline comments sparingly, only for complex logic

## 3. Tools & Frameworks

### Standard Stack
- **Data models**: pydantic (for validation and serialization)
- **CLI**: typer (for command-line interfaces)
- **Web server**: FastAPI (for REST APIs)
- **Testing**: pytest (with top-level test functions and fixtures)
- **Commands**: Makefile (for build and development commands)

### When to Use What
- Need data validation? → Use pydantic models
- Building a CLI tool? → Use typer with rich output
- Creating an API? → Use FastAPI with pydantic models
- Writing tests? → Use pytest with fixtures for setup/teardown
- Need to run a command? → Use Makefile for consistency

## 4. Testing Requirements

### Test Structure
- Keep tests minimal and focused on specific functionality
- Use descriptive test names: `test_user_login_with_invalid_credentials`
- Organize tests in `tests/` directory:
- Use pytest fixtures for setup and teardown, not classes

### Test Coverage Requirements
- **Every new feature** must include tests
- **Every bug fix** must include a test that would have caught the bug
- Aim for high coverage of business logic (not necessarily 100%)

### Running Tests
```bash
make test          # Run all tests
```

## 5. Build & Development Commands

**Always use Makefile commands**—never run tools directly.

### Standard Commands
```bash
make lint      # Run linting (flake8, mypy, etc.)
make format    # Auto-format code (black, isort, etc.)
make tyepcheck # Typecheck through mypy
make test      # Run full test suite
```

### When to Update the Makefile
Update when:
- Adding new development tools (linters, formatters)
- Adding new test categories or build steps
- Changing CI/CD pipeline requirements

### CI/CD
- CI configuration is in `.github/workflows/`
- All PRs must pass CI checks before merging
- CI typically runs: lint, format check, and full test suite

## 6. Documentation Requirements

### When to Update README.md
Update when:
- Adding features users need to know about
- Changing setup or installation steps
- Modifying usage instructions or examples
- Adding new dependencies

### Code Documentation
- Use google style for docstrings
- Public functions and classes: Require docstrings
- Don't add inline comments for simple code
- Complex algorithms: Add inline comments explaining "why", not "what"
- Type hints: Required for all function signatures

## 7. Agentic Development Workflow

### Git operations

Never commit or push changes except if said explicitly in the last context.

### Context7 - Accessing documentation for dependencies

Always use context7 when I need code generation, setup or configuration steps, or
library/API documentation. This means you should automatically use the Context7 MCP
tools to resolve library id and get library docs without me having to explicitly ask.

### Standard Process

```bash
# 1. Create feature branch
git checkout -b feat/your-feature-name

# 2. Make changes following guidelines in this file

# 3. Review changes against CLAUDE.md standards

# 4. Verify code quality
make lint
make test

# 5. Commit and push
git add .
git commit -m "feat: add your feature description"
git push origin feat/your-feature-name

# 6. Create PR with proper title and description
```

### Commit Message Format
Use conventional commits:
- `feat:` new feature
- `fix:` bug fix
- `docs:` documentation changes
- `refactor:` code refactoring
- `test:` adding tests
- `chore:` maintenance tasks

### PR Requirements

**Size and Scope**
- Maximum 500 lines of code changes (excluding generated files)
- Single concern: one feature, fix, or refactoring per PR
- Split larger changes into multiple logical PRs

**PR Description**
Include:
- **Why**: Reason for the change
- **What**: List of changes (bullet points for multiple items)
- **Impact**: Breaking changes or migration notes (if applicable)
- Link to related Linear issues (e.g., "Closes #123")

Keep descriptions concise—match length to complexity. Never state what CI verifies.

**Before Submitting**
- All tests pass (`make test`)
- Code is linted (`make lint`)
- Documentation updated (if needed)
- Reference related issues (e.g., "Closes #123")
