#!/bin/bash
# Run the trader without Python bytecode caching

export PYTHONDONTWRITEBYTECODE=1
source .venv/bin/activate
python main.py "$@"
