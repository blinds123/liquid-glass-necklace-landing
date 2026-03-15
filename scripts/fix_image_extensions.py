import os
import re

CONFIG_FILE = 'product.config'
BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def fix_config_images():
    config_path = os.path.join(BASE_DIR, CONFIG_FILE)
    if not os.path.exists(config_path):
        print(f"Error: {config_path} not found.")
        return

    with open(config_path, 'r') as f:
        lines = f.readlines()

    new_lines = []
    changes_count = 0

    for line in lines:
        # Match lines assigning image paths: KEY="value"
        match = re.search(r'^([A-Z0-9_]+)="(.*)"', line)
        if match:
            key = match.group(1)
            value = match.group(2)
            
            # Check if it looks like a local image path
            if value.startswith('images/'):
                full_path = os.path.join(BASE_DIR, value)
                # Check if file exists
                if not os.path.exists(full_path):
                    # Try finding it with other extensions
                    base, ext = os.path.splitext(full_path)
                    value_base, value_ext = os.path.splitext(value)
                    
                    # Common alternatives to checkout
                    alternatives = ['.png', '.jpg', '.jpeg', '.webp']
                    found_alt_full = None
                    found_alt_rel = None
                    
                    for alt_ext in alternatives:
                        candidate_full = base + alt_ext
                        if os.path.exists(candidate_full):
                            found_alt_full = candidate_full
                            found_alt_rel = value_base + alt_ext
                            break
                    
                    if found_alt_rel:
                        print(f"Fixing {key}: {value} -> {found_alt_rel}")
                        line = f'{key}="{found_alt_rel}"\n'
                        changes_count += 1
                    else:
                         print(f"Warning: File not found for {key}: {value} (and no alternatives found)")

        new_lines.append(line)

    if changes_count > 0:
        with open(config_path, 'w') as f:
            f.writelines(new_lines)
        print(f"Successfully updated {changes_count} image references in {CONFIG_FILE}.")
    else:
        print("No broken image references found that could be auto-fixed.")

if __name__ == "__main__":
    fix_config_images()
