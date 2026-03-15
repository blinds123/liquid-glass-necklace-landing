#!/usr/bin/env python3
"""
Generate 25 testimonial images with celebrity faces + quote overlay
Using Runware API with imagePrompt parameter
"""

import os
import json
import subprocess
import time
import uuid

# Configuration
RUNWARE_API_KEY = "Yqt9KwKUMiO77Jz4806giPlBjZfUaTg2"
MODEL_REF_DIR = "/Users/nelsonchan/Desktop/liquid-glass-necklace-lander/model-references"
OUTPUT_DIR = "/Users/nelsonchan/Desktop/liquid-glass-necklace-lander/images/testimonial"

# Celebrity UUID to filename mapping
CELEBRITY_MAP = {
    "fa2f0032-dc3b-4c20-82c3-d818febbae4f": "001-taylor-swift.jpg",
    "8ca7daf0-73a7-4b6c-8ebf-6ab42be3921c": "002-selena-gomez.jpg",
    "9582ab87-3693-4026-a3f0-b858345ac522": "003-kylie-jenner.jpg",
    "f2942ecb-925a-42c6-8fac-c4de648591fb": "004-hailey-bieber.jpg",
    "1c791cde-e129-4676-b75f-424d11accd30": "005-zendaya.jpg",
    "b965ff34-5326-49ab-a29c-1773b190ff95": "006-sabrina-carpenter.jpg",
    "a790a366-0b8d-40f2-af51-e786744141e9": "007-olivia-rodrigo.jpg",
    "b077fca8-29aa-419f-8707-e593b933c36c": "008-billie-eilish.jpg",
    "ae8fb0f6-12c3-438d-94b2-f077ce05f70b": "009-ariana-grande.jpg",
    "359a84bb-52c6-4aac-a802-2c701840b56f": "010-rihanna.jpg",
    "36593801-13d8-477d-85f0-15f9aa1b62b8": "011-dua-lipa.jpg",
    "94d0a37c-01a0-4ef0-98b6-bad94bb51952": "012-jenna-ortega.jpg",
    "9e49b71b-0093-40f4-ade1-3bde7dcc1fe9": "013-addison-rae.jpg",
    "92f2253e-2e09-4bfc-b45b-33653460c7df": "014-charli-damelio.jpg",
    "bd1ef6e3-3baf-41f1-abcb-d113295a0f1e": "015-emma-chamberlain.jpg",
    "0b0d5503-1752-4061-8969-962423f34223": "016-alix-earle.jpg",
    "d8b62c74-257f-4688-a1df-f31121dada46": "017-nara-smith.jpg",
    "3f41794b-e4b1-4978-a909-24dc4c1d808d": "018-kendall-jenner.jpg",
    "dfbc4b71-f0a9-41df-a12a-6056813c103d": "019-kim-kardashian.jpg",
    "604db8c2-b51f-4fdc-b7a0-a59f410249a4": "020-tate-mcrae.jpg",
    "de257758-13b2-4bb0-b6b9-1d321e2d5bc0": "021-mikayla-nogueira.jpg",
    "b74e48ed-a90d-42e6-8b6b-85f88b64b3e7": "022-madison-beer.jpg",
    "ef073e18-1bcf-4237-bf27-1b3ffcaf6b72": "023-bella-poarch.jpg",
    "65cca5c9-9f62-4462-a81b-d2c5a6b4a6e0": "024-alex-consani.jpg",
    "3394c6ba-63e1-4406-8334-ee9048e2199b": "025-ice-spice.jpg",
}

# Testimonials data
TESTIMONIALS = [
    {"id": 1, "name": "Sarah Mitchell", "quote": "This is literally the prettiest thing I've ever seen. The liquid glass effect is stunning!", "celebrityUuid": "fa2f0032-dc3b-4c20-82c3-d818febbae4f"},
    {"id": 2, "name": "Jessica Chen", "quote": "I've been looking for something like this for months. Worth every penny!", "celebrityUuid": "8ca7daf0-73a7-4b6c-8ebf-6ab42be3921c"},
    {"id": 3, "name": "Amanda Roberts", "quote": "The way the light catches it is insane. Gets so many compliments!", "celebrityUuid": "9582ab87-3693-4026-a3f0-b858345ac522"},
    {"id": 4, "name": "Emily Thompson", "quote": "This would go perfect with my wedding dress. It's absolutely elegant!", "celebrityUuid": "f2942ecb-925a-42c6-8fac-c4de648591fb"},
    {"id": 5, "name": "Rachel Green", "quote": "My friend has this and it's gorgeous in person. Finally got my own!", "celebrityUuid": "1c791cde-e129-4676-b75f-424d11accd30"},
    {"id": 6, "name": "Olivia Martinez", "quote": "The dewdrop effect is so unique. Can't stop staring at it!", "celebrityUuid": "b965ff34-5326-49ab-a29c-1773b190ff95"},
    {"id": 7, "name": "Sophia Williams", "quote": "This would make the perfect gift. Already bought one for my mom!", "celebrityUuid": "a790a366-0b8d-40f2-af51-e786744141e9"},
    {"id": 8, "name": "Isabella Brown", "quote": "Just got mine and it's even better than expected! The quality is amazing.", "celebrityUuid": "b077fca8-29aa-419f-8707-e593b933c36c"},
    {"id": 9, "name": "Ava Johnson", "quote": "This is trending so hard right now. So glad I got mine early!", "celebrityUuid": "ae8fb0f6-12c3-438d-94b2-f077ce05f70b"},
    {"id": 10, "name": "Mia Davis", "quote": "The quality is insane for the price. Looks way more expensive!", "celebrityUuid": "359a84bb-52c6-4aac-a802-2c701840b56f"},
    {"id": 11, "name": "Charlotte Wilson", "quote": "I've seen this go viral so many times. It really is that beautiful!", "celebrityUuid": "36593801-13d8-477d-85f0-15f9aa1b62b8"},
    {"id": 12, "name": "Amelia Taylor", "quote": "The sparkle is unreal. It catches every bit of light beautifully!", "celebrityUuid": "94d0a37c-01a0-4ef0-98b6-bad94bb51952"},
    {"id": 13, "name": "Harper Anderson", "quote": "This is giving main character energy. Absolutely obsessed!", "celebrityUuid": "9e49b71b-0093-40f4-ade1-3bde7dcc1fe9"},
    {"id": 14, "name": "Evelyn Thomas", "quote": "Perfect for summer outfits. Goes with everything I wear!", "celebrityUuid": "92f2253e-2e09-4bfc-b45b-33653460c7df"},
    {"id": 15, "name": "Abigail Jackson", "quote": "Where can I get this?? Need it NOW - finally found it and ordered instantly!", "celebrityUuid": "bd1ef6e3-3baf-41f1-abcb-d113295a0f1e"},
    {"id": 16, "name": "Elizabeth White", "quote": "Worth every dollar spent!", "celebrityUuid": "0b0d5503-1752-4061-8969-962423f34223"},
    {"id": 17, "name": "Sofia Harris", "quote": "Ordered mine yesterday can't wait! Arrived even faster than expected!", "celebrityUuid": "d8b62c74-257f-4688-a1df-f31121dada46"},
    {"id": 18, "name": "Avery Clark", "quote": "Adding to my cart right now. Best decision I made this month!", "celebrityUuid": "3f41794b-e4b1-4978-a909-24dc4c1d808d"},
    {"id": 19, "name": "Ella Lewis", "quote": "Saw this on Instagram and had to find it here. Even better in person!", "celebrityUuid": "dfbc4b71-f0a9-41df-a12a-6056813c103d"},
    {"id": 20, "name": "Scarlett Walker", "quote": "My order is on the way can't wait to style it. Already planning outfits!", "celebrityUuid": "604db8c2-b51f-4fdc-b7a0-a59f410249a4"},
    {"id": 21, "name": "Grace Lee", "quote": "The liquid glass effect is so realistic. People think it's real trapped dew!", "celebrityUuid": "de257758-13b2-4bb0-b6b9-1d321e2d5bc0"},
    {"id": 22, "name": "Chloe Hall", "quote": "This necklace is my new favorite piece. It completes any look!", "celebrityUuid": "b74e48ed-a90d-42e6-8b6b-85f88b64b3e7"},
    {"id": 23, "name": "Victoria Allen", "quote": "Received so many compliments at brunch. Everyone wanted the link!", "celebrityUuid": "ef073e18-1bcf-4237-bf27-1b3ffcaf6b72"},
    {"id": 24, "name": "Riley Young", "quote": "The craftsmanship is incredible. You can tell it's high quality!", "celebrityUuid": "65cca5c9-9f62-4462-a81b-d2c5a6b4a6e0"},
    {"id": 25, "name": "Aria King", "quote": "This is the most unique piece in my jewelry collection. Love it!", "celebrityUuid": "3394c6ba-63e1-4406-8334-ee9048e2199b"},
]


def generate_image_runware(celeb_path, seed, output_path):
    """Generate image using Runware API with imagePrompt parameter"""
    task_uuid = str(uuid.uuid4())
    
    # Build the curl command
    cmd = [
        "curl", "-s", "-X", "POST", "https://api.runware.ai/v1/image-inference",
        "-H", "Content-Type: application/json",
        "-H", f"Authorization: Bearer {RUNWARE_API_KEY}",
        "--data-binary", f'''[{{
            "taskType": "imageInference",
            "taskUUID": "{task_uuid}",
            "positivePrompt": "Young woman wearing elegant liquid glass necklace with trapped dew drops, selfie style, iPhone 17 Pro Max camera, casual authentic look, soft natural lighting from window, visible pores on skin, natural matte finish, slight skin texture, authentic UGC energy",
            "negativePrompt": "airbrushed skin, plastic skin, perfect skin, smooth skin, flawless complexion, dewy skin, oily sheen, glossy face, HDR skin, studio portrait lighting, commercial photography, fake smile, stiff pose, CGI, digital art, illustration, cartoon, anime, painting, render, 3D, artificial, synthetic, mannequin, doll-like, overly saturated, stock photo, beauty retouching, skin smoothing filter",
            "width": 1024,
            "height": 1024,
            "model": "runware:400@2",
            "steps": 35,
            "CFGScale": 3.5,
            "numberResults": 1,
            "imagePrompt": "{celeb_path}",
            "seed": {seed},
            "outputFormat": "WEBP",
            "outputType": "base64Data"
        }}]'''
    ]
    
    # Run curl and capture output
    result = subprocess.run(cmd, capture_output=True, text=True)
    
    if result.returncode != 0:
        print(f"  Error calling Runware API: {result.stderr}")
        return False
    
    # Parse JSON response
    try:
        import json
        response = json.loads(result.stdout)
        if 'data' in response and len(response['data']) > 0:
            image_data = response['data'][0].get('imageBase64Data')
            if image_data:
                # Decode base64 and save
                import base64
                img_bytes = base64.b64decode(image_data)
                with open(output_path, 'wb') as f:
                    f.write(img_bytes)
                return True
            else:
                print(f"  No imageBase64Data in response")
        if 'errors' in response:
            print(f"  API Error: {response['errors']}")
    except Exception as e:
        print(f"  Error parsing response: {e}")
        print(f"  Response: {result.stdout[:500]}")
    
    return False


def add_text_overlay(image_path, quote, name, output_path):
    """Add testimonial text overlay to image"""
    from PIL import Image, ImageDraw, ImageFont
    
    # Open the image
    img = Image.open(image_path)
    
    # Resize to 800x800
    img = img.resize((800, 800), Image.LANCZOS)
    
    # Create drawing context
    draw = ImageDraw.Draw(img)
    
    # Try to use a nice font, fall back to default
    try:
        # Try common font locations on macOS
        font_paths = [
            "/System/Library/Fonts/Helvetica.ttc",
            "/Library/Fonts/Arial.ttf",
            "/System/Library/Fonts/Arial.ttc",
        ]
        font = None
        for fp in font_paths:
            if os.path.exists(fp):
                font = ImageFont.truetype(fp, 24)
                break
        if font is None:
            font = ImageFont.load_default()
    except:
        font = ImageFont.load_default()
    
    # Text settings
    text_color = (255, 255, 255)  # White
    shadow_color = (0, 0, 0)  # Black shadow for readability
    
    # Wrap quote text
    def wrap_text(text, max_width):
        words = text.split()
        lines = []
        current_line = []
        for word in words:
            test_line = ' '.join(current_line + [word])
            # Estimate width (rough approximation)
            if len(test_line) * 8 < max_width:
                current_line.append(word)
            else:
                if current_line:
                    lines.append(' '.join(current_line))
                current_line = [word]
        if current_line:
            lines.append(' '.join(current_line))
        return lines
    
    # Draw quote with wrapping
    quote_lines = wrap_text(f'"{quote}"', 700)
    
    # Position text at bottom of image
    y_pos = 550
    
    # Draw each line of quote
    for line in quote_lines:
        # Draw shadow
        draw.text((402, y_pos + 2), line, font=font, fill=shadow_color)
        # Draw text
        draw.text((400, y_pos), line, font=font, fill=text_color)
        y_pos += 30
    
    # Draw name
    name_text = f"— {name}"
    draw.text((402, y_pos + 2), name_text, font=font, fill=shadow_color)
    draw.text((400, y_pos), name_text, font=font, fill=text_color)
    y_pos += 35
    
    # Draw 5 stars
    star_text = "★★★★★"
    draw.text((402, y_pos + 2), star_text, font=font, fill=(255, 200, 0))  # Gold shadow
    draw.text((400, y_pos), star_text, font=font, fill=(255, 215, 0))  # Gold
    
    # Save
    img.save(output_path, "WEBP", quality=90)
    return True


def main():
    # Ensure output directory exists
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    
    # Track success/failure
    success_count = 0
    fail_count = 0
    
    # Process each testimonial
    for test in TESTIMONIALS:
        test_id = test['id']
        name = test['name']
        quote = test['quote']
        celeb_uuid = test['celebrityUuid']
        
        # Get celebrity reference image
        celeb_file = CELEBRITY_MAP.get(celeb_uuid)
        if not celeb_file:
            print(f"✗ Testimonial {test_id}: Unknown celebrity UUID {celeb_uuid}")
            fail_count += 1
            continue
        
        celeb_path = os.path.join(MODEL_REF_DIR, celeb_file)
        if not os.path.exists(celeb_path):
            print(f"✗ Testimonial {test_id}: Celebrity image not found: {celeb_path}")
            fail_count += 1
            continue
        
        # Output paths
        temp_path = os.path.join(OUTPUT_DIR, f"testimonial-{test_id:02d}_temp.webp")
        final_path = os.path.join(OUTPUT_DIR, f"testimonial-{test_id:02d}.webp")
        
        # Seed for this image
        seed = 20000 + test_id
        
        print(f"Generating testimonial-{test_id:02d}.webp (seed: {seed})...")
        
        # Generate base image
        success = generate_image_runware(celeb_path, seed, temp_path)
        
        if success and os.path.exists(temp_path):
            # Add text overlay
            add_text_overlay(temp_path, quote, name, final_path)
            
            # Remove temp file
            if os.path.exists(temp_path):
                os.remove(temp_path)
            
            print(f"✓ testimonial-{test_id:02d}.webp created")
            success_count += 1
        else:
            print(f"✗ Failed to create testimonial-{test_id:02d}.webp")
            fail_count += 1
        
        # Small delay to avoid rate limiting
        time.sleep(1)
    
    # Summary
    print("\n" + "="*50)
    print(f"Summary: {success_count} succeeded, {fail_count} failed")
    print("\nGenerated testimonial images:")
    for f in sorted(os.listdir(OUTPUT_DIR)):
        if f.startswith("testimonial-") and f.endswith(".webp") and not f.endswith("_temp.webp"):
            print(f"  {f}")
    print("="*50)


if __name__ == "__main__":
    main()
