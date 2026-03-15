#!/bin/bash
# Phase 5 Pre-Validation Script
# Verifies all inputs are ready before Runware image generation

echo "=== Teddy Phase 5 Pre-Validation ==="
echo ""

# Check model reference
MODEL_NUM=${1:-18}  # Default to Kendall Jenner
MODEL_FILE=$(printf "model-references/%03d-*.jpg" $MODEL_NUM)

echo "Checking Model Reference #$MODEL_NUM..."
if ls $MODEL_FILE >/dev/null 2>&1; then
    echo "✅ Model reference found: $(ls $MODEL_FILE)"
else
    echo "❌ Model reference #$MODEL_NUM not found!"
    exit 1
fi

# Check product reference
echo ""
echo "Checking Product Reference..."
if [ -f "product-reference/product.jpg" ]; then
    echo "✅ Product reference found: product-reference/product.jpg"
elif [ -f "product-reference/product.png" ]; then
    echo "✅ Product reference found: product-reference/product.png"
else
    echo "❌ Product reference not found in product-reference/"
    echo "   Please upload product image to product-reference/"
    exit 1
fi

# Check prompts file
echo ""
echo "Checking Prompts..."
if [ -f "prompts.txt" ]; then
    PROMPT_COUNT=$(wc -l < prompts.txt)
    echo "✅ Prompts file found ($PROMPT_COUNT prompts)"
    if [ "$PROMPT_COUNT" -lt 31 ]; then
        echo "⚠️  Warning: Only $PROMPT_COUNT prompts, expected 31"
    fi
else
    echo "❌ prompts.txt not found!"
    exit 1
fi

# Check output directories
echo ""
echo "Checking Output Directories..."
for dir in images/product images/testimonials images/founder; do
    if [ -d "$dir" ]; then
        echo "✅ $dir/ exists"
    else
        echo "Creating $dir/"
        mkdir -p "$dir"
    fi
done

echo ""
echo "=== Validation Complete ==="
echo "Ready for Phase 5 image generation!"
