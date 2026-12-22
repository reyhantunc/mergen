# Mergen graphic logo

Archived original geometric M/focus emblem, gold focus diamond and outlined MERGEN wordmark. These files are retained as reversible design assets; the current header uses the restored radar emblem and MERGEN wordmark. These archived graphics are not the active header logo.

Files:
- mergen-logo-light.svg / mergen-logo-dark.svg: editable vector masters; text is outlined, not loaded as a font at runtime.
- mergen-logo-light.png / mergen-logo-dark.png: transparent 2400×560 exports used by Flutter, with theme-specific contrast.
- logo-preview.png: light/dark comparison sheet.

Regenerate from frontend with:

    /usr/bin/python3 tool/generate_brand.py

The build-time generator uses local system pycairo and DejaVu Sans Bold (the app already ships the DejaVu family and its license). No new Flutter dependency, remote font, icon service or image generation service is required. Preserve the complete lockup's 600:140 aspect ratio. Source geometry is in the generator; the SVGs contain outlined paths. The original design is not a trademark-clearance claim.
