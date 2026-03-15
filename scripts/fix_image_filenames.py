import os
import re

CONFIG_FILE = 'product.config'
BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def fix_filenames():
    config_path = os.path.join(BASE_DIR, CONFIG_FILE)
    if not os.path.exists(config_path):
        print(f"Error: {config_path} not found.")
        return

    with open(config_path, 'r') as f:
        lines = f.readlines()

    new_lines = []
    changes_count = 0

    for line in lines:
        match = re.search(r'^([A-Z0-9_]+)="(.*)"', line)
        if match:
            key = match.group(1)
            value = match.group(2)
            
            if value.startswith('images/'):
                full_path = os.path.join(BASE_DIR, value)
                
                # Check if file still doesn't exist (after previous fix)
                if not os.path.exists(full_path):
                    # Check for "testimonial" vs "testimonials" mismatch
                    if 'testimonial-' in value:
                        new_value = value.replace('testimonial-', 'testimonials-')
                        # Check if new value exists (with potentially different extension too)
                        new_full_path = os.path.join(BASE_DIR, new_value)
                        
                        # Use the extension logic again because the previous script might have missed it 
                        # if the base filename was wrong.
                        if not os.path.exists(new_full_path):
                             base, ext = os.path.splitext(new_full_path)
                             alternatives = ['.png', '.jpg', '.jpeg', '.webp']
                             for alt_ext in alternatives:
                                 if os.path.exists(base + alt_ext):
                                     new_value = os.path.splitext(new_value)[0] + alt_ext
                                     break
                                     
                        # Double check existence of final candidate
                        if os.path.exists(os.path.join(BASE_DIR, new_value)):
                            print(f"Fixing {key}: {value} -> {new_value}")
                            line = f'{key}="{new_value}"\n'
                            changes_count += 1
                        else:
                            print(f"Warning: Still could not find file for {key}: {value} (tried {new_value})")

        new_lines.append(line)

    if changes_count > 0:
        with open(config_path, 'w') as f:
            f.writelines(new_lines)
        print(f"Successfully updated {changes_count} filename references in {CONFIG_FILE}.")
    else:
        print("No filename mismatches found to fix.")

if __name__ == "__main__":
    fix_filenames()
