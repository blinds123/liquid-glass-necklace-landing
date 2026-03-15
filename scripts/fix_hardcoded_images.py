import os
import re
import glob

CONFIG_FILE = 'product.config'
SECTIONS_DIR = 'sections'
BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def fix_hardcoded():
    config_path = os.path.join(BASE_DIR, CONFIG_FILE)
    sections_path = os.path.join(BASE_DIR, SECTIONS_DIR)
    
    # 1. Build a map of CurrentPath -> Variable
    # And potentially OldPath -> Variable (assuming .webp mismatch)
    
    replacements = {}
    
    with open(config_path, 'r') as f:
        for line in f:
            match = re.search(r'^([A-Z0-9_]+)="(.*)"', line)
            if match:
                key = match.group(1)
                value = match.group(2)
                
                if value.startswith('images/'):
                    # Create generic replacement: path -> {{KEY}}
                    replacements[value] = f'{{{{{key}}}}}'
                    
                    # Also handle .webp legacy if current is .png
                    if value.endswith('.png'):
                        webp_val = value[:-4] + '.webp'
                        replacements[webp_val] = f'{{{{{key}}}}}'

    # 2. Iterate sections
    files = glob.glob(os.path.join(sections_path, '*.html'))
    
    for file_path in files:
        with open(file_path, 'r') as f:
            content = f.read()
            
        original_content = content
        
        # Apply replacements
        # Sort by length descending to avoid partial matches
        for path, var in sorted(replacements.items(), key=lambda x: len(x[0]), reverse=True):
             if path in content:
                 print(f"[{os.path.basename(file_path)}] Replaced {path} -> {var}")
                 content = content.replace(path, var)
        
        if content != original_content:
            with open(file_path, 'w') as f:
                f.write(content)

if __name__ == "__main__":
    fix_hardcoded()
