# Project Development Guidelines for Claude Code

This file contains coding standards, conventions, and workflows for this project. Claude Code must follow these guidelines when making any code changes.

## 1. Development Philosophy

### Core Principles
- **Accuracy**: Implement only what the user explicitly requests. Don't invent features or make assumptions.
- **Minimalism**: Do only what is needed now. Don't anticipate future requirements or potential problems.
- **Simplicity**: Keep code straightforward and easy to understand. Avoid over-engineering.
- **Compliance**: Always run `make all` before finishing a task to ensure code quality and compliance with standards.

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

## Naming Guidelines
- Methods and classe should have a verb
- Variables should have descriptive names
- Avoid abbreviations unless they are well-known (e.g., `url`, `api`)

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
- Use google style for docstrings
- Use comments to explain "why" something is done, not "what" it does
- Avoid obvious comments that repeat the code
- Use inline comments sparingly, only for complex logic
- Do not use separator comments (e.g., `# ---` or `# ===`) in code files
- Public functions and classes: Require docstrings
- Don't add inline comments for simple code
- Complex algorithms: Add inline comments explaining "why", not "what"

## 3. Frameworks stack

- **Data models**: pydantic (for validation and serialization)
- **CLI**: typer (for command-line interfaces)
- **Web server**: FastAPI (for REST APIs)
- **Testing**: pytest (with top-level test functions and fixtures)
- **Commands**: Makefile (for build and development commands)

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

### Dependencies and Lock File
- Use `uv add <package>` to add dependencies and `uv remove <package>` to remove them
- The lock file (`uv.lock`) should only be modified through uv commands, never manually
- Keep dependencies sorted alphabetically in `pyproject.toml`

### Standard Commands
```bash
make all       # Run all checks (lint, format, typecheck, test)
make lint      # Run linting (flake8, mypy, etc.)
make format    # Auto-format code (black, isort, etc.)
make typecheck # Typecheck through mypy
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

## 6. Repository/project requirements

### When to Update README.md
The README.md is targetting developers, not end-users. Update it when:
- Adding new features that require setup or configuration
- Changing existing features that affect setup or usage
- Modifying installation instructions
- Adding new commands or tools that developers need to know about

## 7. Agentic Development Workflow

### Git operations

Never commit or push changes except if said explicitly in the last context.

### Context7 - Accessing documentation for dependencies

Always use context7 when I need code generation, setup or configuration steps, or
library/API documentation. This means you should automatically use the Context7 MCP
tools to resolve library id and get library docs without me having to explicitly ask.

### Standard Process

Always run `make all` before finishing any task to ensure code quality and compliance with standards.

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

## 8. Frequent Agentic mistakes

- Do unrelated changes:
  - Rename varibales - that's not part of the task
- Import should be at the top of the file
- Add unused arguments to functions - add arguments only if they are strictly necesary
