# pixelvault-game-store
Programming 3 Requirements

# 🎮 PixelVault Games (COBOL E-Commerce Store)

An online game storefront powered by a **GnuCOBOL** business logic engine, a **Python Flask** REST API, and a separated **HTML/CSS/JS** frontend.

## Architecture
- **Frontend (`frontend/`):** Displays game catalog, quantities, and COBOL-verified receipts.
- **API Bridge (`backend/app.py`):** Passes cart orders from the UI to the compiled COBOL executable and returns JSON.
- **COBOL Engine (`cobol/checkout.cob`):** Validates product IDs and stock limits, calculates subtotals, applies a 10% discount on orders >= $100, and computes 12% tax.

## How to Run
1. `cobc -x -free cobol/checkout.cob -o backend/checkout_engine`
2. `python backend/app.py`