#!/bin/bash

# Generate 25 testimonial images using Runware API with celebrity IP-Adapter

export RUNWARE_API_KEY="Yqt9KwKUMiO77Jz4806giPlBjZfUaTg2"
SEED_IMAGE="/Users/nelsonchan/Downloads/Untitled_Project.png"
MODEL_REF_DIR="/Users/nelsonchan/Desktop/liquid-glass-necklace-lander/model-references"
OUTPUT_DIR="/Users/nelsonchan/Desktop/liquid-glass-necklace-lander/images/testimonial"

# Celebrity UUID to filename mapping
declare -A celebrity_map
celebrity_map["fa2f0032-dc3b-4c20-82c3-d818febbae4f"]="001-taylor-swift.jpg"
celebrity_map["8ca7daf0-73a7-4b6c-8ebf-6ab42be3921c"]="002-selena-gomez.jpg"
celebrity_map["9582ab87-3693-4026-a3f0-b858345ac522"]="003-kylie-jenner.jpg"
celebrity_map["f2942ecb-925a-42c6-8fac-c4de648591fb"]="004-hailey-bieber.jpg"
celebrity_map["1c791cde-e129-4676-b75f-424d11accd30"]="005-zendaya.jpg"
celebrity_map["b965ff34-5326-49ab-a29c-1773b190ff95"]="006-sabrina-carpenter.jpg"
celebrity_map["a790a366-0b8d-40f2-af51-e786744141e9"]="007-olivia-rodrigo.jpg"
celebrity_map["b077fca8-29aa-419f-8707-e593b933c36c"]="008-billie-eilish.jpg"
celebrity_map["ae8fb0f6-12c3-438d-94b2-f077ce05f70b"]="009-ariana-grande.jpg"
celebrity_map["359a84bb-52c6-4aac-a802-2c701840b56f"]="010-rihanna.jpg"
celebrity_map["36593801-13d8-477d-85f0-15f9aa1b62b8"]="011-dua-lipa.jpg"
celebrity_map["94d0a37c-01a0-4ef0-98b6-bad94bb51952"]="012-jenna-ortega.jpg"
celebrity_map["9e49b71b-0093-40f4-ade1-3bde7dcc1fe9"]="013-addison-rae.jpg"
celebrity_map["92f2253e-2e09-4bfc-b45b-33653460c7df"]="014-charli-damelio.jpg"
celebrity_map["bd1ef6e3-3baf-41f1-abcb-d113295a0f1e"]="015-emma-chamberlain.jpg"
celebrity_map["0b0d5503-1752-4061-8969-962423f34223"]="016-alix-earle.jpg"
celebrity_map["d8b62c74-257f-4688-a1df-f31121dada46"]="017-nara-smith.jpg"
celebrity_map["3f41794b-e4b1-4978-a909-24dc4c1d808d"]="018-kendall-jenner.jpg"
celebrity_map["dfbc4b71-f0a9-41df-a12a-6056813c103d"]="019-kim-kardashian.jpg"
celebrity_map["604db8c2-b51f-4fdc-b7a0-a59f410249a4"]="020-tate-mcrae.jpg"
celebrity_map["de257758-13b2-4bb0-b6b9-1d321e2d5bc0"]="021-mikayla-nogueira.jpg"
celebrity_map["b74e48ed-a90d-42e6-8b6b-85f88b64b3e7"]="022-madison-beer.jpg"
celebrity_map["ef073e18-1bcf-4237-bf27-1b3ffcaf6b72"]="023-bella-poarch.jpg"
celebrity_map["65cca5c9-9f62-4462-a81b-d2c5a6b4a6e0"]="024-alex-consani.jpg"
celebrity_map["3394c6ba-63e1-4406-8334-ee9048e2199b"]="025-ice-spice.jpg"

# Testimonial data (id, name, quote, celebrityUuid)
# Using seeds 20001-20025 for testimonials
testimonials=(
  "1|Sarah Mitchell|This is literally the prettiest thing I've ever seen. The liquid glass effect is stunning!|fa2f0032-dc3b-4c20-82c3-d818febbae4f"
  "2|Jessica Chen|I've been looking for something like this for months. Worth every penny!|8ca7daf0-73a7-4b6c-8ebf-6ab42be3921c"
  "3|Amanda Roberts|The way the light catches it is insane. Gets so many compliments!|9582ab87-3693-4026-a3f0-b858345ac522"
  "4|Emily Thompson|This would go perfect with my wedding dress. It's absolutely elegant!|f2942ecb-925a-42c6-8fac-c4de648591fb"
  "5|Rachel Green|My friend has this and it's gorgeous in person. Finally got my own!|1c791cde-e129-4676-b75f-424d11accd30"
  "6|Olivia Martinez|The dewdrop effect is so unique. Can't stop staring at it!|b965ff34-5326-49ab-a29c-1773b190ff95"
  "7|Sophia Williams|This would make the perfect gift. Already bought one for my mom!|a790a366-0b8d-40f2-af51-e786744141e9"
  "8|Isabella Brown|Just got mine and it's even better than expected! The quality is amazing.|b077fca8-29aa-419f-8707-e593b933c36c"
  "9|Ava Johnson|This is trending so hard right now. So glad I got mine early!|ae8fb0f6-12c3-438d-94b2-f077ce05f70b"
  "10|Mia Davis|The quality is insane for the price. Looks way more expensive!|359a84bb-52c6-4aac-a802-2c701840b56f"
  "11|Charlotte Wilson|I've seen this go viral so many times. It really is that beautiful!|36593801-13d8-477d-85f0-15f9aa1b62b8"
  "12|Amelia Harper|The sparkle is unreal. It catches every bit of light beautifully!|94d0a37c-01a0-4ef0-98b6-bad94bb51952"
  "13|Harper Anderson|This is giving main character energy. Absolutely obsessed!|9e49b71b-0093-40f4-ade1-3bde7dcc1fe9"
  "14|Evelyn Thomas|Perfect for summer outfits. Goes with everything I wear!|92f2253e-2e09-4bfc-b45b-33653460c7df"
  "15|Abigail Jackson|Where can I get this?? Need it NOW - finally found it and ordered instantly!|bd1ef6e3-3baf-41f1-abcb-d113295a0f1e"
  "16|Elizabeth White|Worth every dollar spent!|0b0d5503-1752-4061-8969-962423f34223"
  "17|Sofia Harris|Ordered mine yesterday can't wait! Arrived even faster than expected!|d8b62c74-257f-4688-a1df-f31121dada46"
  "18|Avery Clark|Adding to my cart right now. Best decision I made this month!|3f41794b-e4b1-4978-a909-24dc4c1d808d"
  "19|Ella Lewis|Saw this on Instagram and had to find it here. Even better in person!|dfbc4b71-f0a9-41df-a12a-6056813c103d"
  "20|Scarlett Walker|My order is on the way can't wait to style it. Already planning outfits!|604db8c2-b51f-4fdc-b7a0-a59f410249a4"
  "21|Grace Lee|The liquid glass effect is so realistic. People think it's real trapped dew!|de257758-13b2-4bb0-b6b9-1d321e2d5bc0"
  "22|Chloe Hall|This necklace is my new favorite piece. It completes any look!|b74e48ed-a90d-42e6-8b6b-85f88b64b3e7"
  "23|Victoria Allen|Received so many compliments at brunch. Everyone wanted the link!|ef073e18-1bcf-4237-bf27-1b3ffcaf6b72"
  "24|Riley Young|The craftsmanship is incredible. You can tell it's high quality!|65cca5c9-9f62-4462-a81b-d2c5a6b4a6e0"
  "25|Aria King|This is the most unique piece in my jewelry collection. Love it!|3394c6ba-63e1-4406-8334-ee9048e2199b"
)

# Generate each testimonial image
for test in "${testimonials[@]}"; do
  IFS='|' read -r id name quote uuid <<< "$test"
  
  # Get celebrity image file
  celeb_file="${celebrity_map[$uuid]}"
  celeb_path="$MODEL_REF_DIR/$celeb_file"
  
  # Set seed (20001 + id - 1)
  seed=$((20000 + id))
  
  echo "Generating testimonial-$id.webp (seed: $seed)..."
  
  uuid_gen=$(uuidgen | tr '[:upper:]' '[:lower:]')
  
  # Generate image with Runware API using IP-Adapter
  curl -s -X POST https://api.runware.ai/v1/image-inference \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $RUNWARE_API_KEY" \
    -d "[{
      \"taskType\": \"imageInference\",
      \"taskUUID\": \"$uuid_gen\",
      \"positivePrompt\": \"Young woman wearing elegant liquid glass necklace, selfie style, iPhone 17 Pro Max camera, casual authentic look, soft natural lighting from window, neutral background, visible pores on skin, natural matte finish, slight skin texture, authentic UGC energy\",
      \"negativePrompt\": \"airbrushed skin, plastic skin, perfect skin, smooth skin, flawless complexion, dewy skin, oily sheen, glossy face, HDR skin, studio portrait lighting, commercial photography, fake smile, stiff pose, CGI, digital art, illustration, cartoon, anime, painting, render, 3D, artificial, synthetic, mannequin, doll-like, overly saturated, stock photo lighting, beauty retouching, skin smoothing filter\",
      \"width\": 1024,
      \"height\": 1024,
      \"model\": \"runware:400@2\",
      \"steps\": 35,
      \"CFGScale\": 3.5,
      \"numberResults\": 1,
      \"seedImage\": \"$SEED_IMAGE\",
      \"ipAdapters\": [
        {
          \"model\": \"runware:105@1\",
          \"guideImage\": \"$celeb_path\",
          \"weight\": 0.7
        }
      ],
      \"seed\": $seed,
      \"outputFormat\": \"WEBP\",
      \"outputType\": \"base64Data\"
    }]" | jq -r '.data[0].imageBase64Data' | base64 -d > "$OUTPUT_DIR/testimonial-$(printf '%02d' $id).webp"
  
  if [ -f "$OUTPUT_DIR/testimonial-$(printf '%02d' $id).webp" ]; then
    echo "✓ testimonial-$id.webp created"
  else
    echo "✗ Failed to create testimonial-$id.webp"
  fi
  
  # Small delay to avoid rate limiting
  sleep 1
done

echo "Done! Generated 25 testimonial images."
ls -la "$OUTPUT_DIR" | grep testimonial
