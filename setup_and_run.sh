#!/bin/bash

# Configuration
VENV_DIR="venv"
MAIN_SCRIPT="main.py"
ENV_FILE=".env"

echo "🚀 Starting Setup and Run script for Sonph Code Agent..."

# 1. Check for Python installation
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 is not installed. Please install Python 3 and try again."
    exit 1
fi

# 2. API Key Configuration
if [ ! -f "$ENV_FILE" ]; then
    echo "⚠️  No .env file found. Let's configure your API key."
    echo "Which provider would you like to use?"
    echo "1) Anthropic (Claude)"
    echo "2) DeepSeek"
    echo "3) xAI (Grok)"
    read -p "Enter number (1-3): " provider_choice

    case $provider_choice in
        1)
            provider="claude"
            read -p "Enter your Anthropic API Key: " api_key
            echo "ANTHROPIC_API_KEY=$api_key" > "$ENV_FILE"
            ;;
        2)
            provider="deepseek"
            read -p "Enter your DeepSeek API Key: " api_key
            echo "DEEPSEEK_API_KEY=$api_key" > "$ENV_FILE"
            ;;
        3)
            provider="grok"
            read -p "Enter your xAI (Grok) API Key: " api_key
            echo "XAI_API_KEY=$api_key" > "$ENV_FILE"
            ;;
        *)
            echo "❌ Invalid choice. Defaulting to Claude (you'll need to edit .env manually)."
            provider="claude"
            echo "ANTHROPIC_API_KEY=your_key_here" > "$ENV_FILE"
            ;;
    esac
    
    echo "SONPH_LLM_PROVIDER=$provider" >> "$ENV_FILE"
    echo "✅ Created .env file."
fi

# 3. Create Virtual Environment if it doesn't exist
if [ ! -d "$VENV_DIR" ]; then
    echo "📦 Creating virtual environment in '$VENV_DIR'..."
    python3 -m venv "$VENV_DIR"
else
    echo "✅ Virtual environment '$VENV_DIR' already exists."
fi

# 4. Activate Virtual Environment
echo "🔌 Activating virtual environment..."
source "$VENV_DIR/bin/activate"

# 5. Install Dependencies
echo "⬇️  Updating pip and installing dependencies..."
# Upgrade pip to ensure support for pyproject.toml
python3 -m pip install --upgrade pip

# Try installing in editable mode first, fallback to standard install
if ! pip install -e .; then
    echo "⚠️ Editable install failed. Attempting standard install..."
    pip install .
fi

# 6. Run the Application
if [ -f "$MAIN_SCRIPT" ]; then
    echo "✨ Setup complete. Launching agent..."
    echo "----------------------------------------"
    # Load .env variables for the run
    # Note: python-dotenv in the app will also load them, but this helps if needed earlier
    export $(grep -v '^#' .env | xargs)
    python "$MAIN_SCRIPT"
else
    echo "❌ Error: '$MAIN_SCRIPT' not found in current directory."
    exit 1
fi
