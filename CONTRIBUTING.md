# Contributing to FinAI Fraud Detection

Thank you for your interest in contributing to FinAI! This document provides guidelines for contributing to the project.

## Code of Conduct

- Be respectful and inclusive
- Welcome newcomers and help them get started
- Focus on constructive feedback
- Respect differing viewpoints and experiences

## How to Contribute

### Reporting Bugs

1. Check if the bug has already been reported in Issues
2. If not, create a new issue with:
   - Clear title and description
   - Steps to reproduce
   - Expected vs actual behavior
   - Screenshots if applicable
   - Environment details (OS, Python version, etc.)

### Suggesting Features

1. Check if the feature has been suggested
2. Create a new issue with:
   - Clear description of the feature
   - Use cases and benefits
   - Possible implementation approach

### Pull Requests

1. **Fork the repository**
2. **Create a feature branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

3. **Make your changes**
   - Follow the existing code style
   - Add tests for new features
   - Update documentation as needed

4. **Test your changes**
   ```bash
   # Backend tests
   pytest backend/tests/
   
   # Frontend tests
   cd frontend/sentinel-ai && npm run test
   ```

5. **Commit with clear messages**
   ```bash
   git commit -m "feat: add new fraud detection rule"
   git commit -m "fix: resolve database connection timeout"
   git commit -m "docs: update API documentation"
   ```

6. **Push to your fork**
   ```bash
   git push origin feature/your-feature-name
   ```

7. **Create a Pull Request**
   - Provide clear description of changes
   - Reference related issues
   - Ensure CI checks pass

## Development Setup

```bash
# Clone your fork
git clone https://github.com/YOUR_USERNAME/finai-fraud-detection.git
cd finai-fraud-detection

# Backend setup
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt

# Frontend setup
cd frontend/sentinel-ai
npm install

# Database setup
createdb VH_Hack
psql -d VH_Hack -f backend/database/schema.sql
```

## Code Style

### Python (Backend)
- Follow PEP 8
- Use type hints
- Maximum line length: 100 characters
- Use docstrings for functions and classes

```python
def calculate_risk_score(transaction: dict, models: dict) -> float:
    """
    Calculate fraud risk score for a transaction.
    
    Args:
        transaction: Transaction data dictionary
        models: Pre-loaded ML models and statistics
        
    Returns:
        Risk score between 0.0 and 1.0
    """
    pass
```

### TypeScript (Frontend)
- Use TypeScript strict mode
- Follow Airbnb style guide
- Use functional components with hooks
- Proper type definitions

```typescript
interface Transaction {
  Transaction_ID: string;
  Amount: string;
  // ...
}

const TransactionCard: React.FC<{ transaction: Transaction }> = ({ transaction }) => {
  // Component logic
};
```

## Testing Guidelines

### Backend Tests
```python
# backend/tests/test_feature.py
import pytest

def test_fraud_detection():
    """Test fraud detection logic."""
    # Arrange
    transaction = {...}
    
    # Act
    result = detect_fraud(transaction)
    
    # Assert
    assert result.risk_score > 0.5
```

### Frontend Tests
```typescript
// src/components/__tests__/Component.test.tsx
import { render, screen } from '@testing-library/react';

test('renders transaction details', () => {
  render(<TransactionCard transaction={mockTransaction} />);
  expect(screen.getByText(/TXN-001/i)).toBeInTheDocument();
});
```

## Documentation

- Update README.md for major features
- Add API documentation in docs/API.md
- Include inline code comments for complex logic
- Update CHANGELOG.md

## Commit Message Convention

Use conventional commits:

- `feat:` New feature
- `fix:` Bug fix
- `docs:` Documentation changes
- `style:` Code style changes (formatting)
- `refactor:` Code refactoring
- `test:` Adding or updating tests
- `chore:` Maintenance tasks

Examples:
```
feat: add velocity-based fraud detection rule
fix: resolve database connection pool exhaustion
docs: update deployment guide for AWS
refactor: extract scoring logic into separate module
```

## Review Process

1. Maintainers will review your PR
2. Address any requested changes
3. Once approved, your PR will be merged
4. Your contribution will be credited in CHANGELOG.md

## Questions?

Feel free to:
- Open an issue for questions
- Join our discussions
- Reach out to maintainers

Thank you for contributing! 🎉
