# Splash

Figma cover `33:333` (1280×800). One state: black fill `#181818` (`AppColors.textPrimary`, Figma color-black) and the white ÍDOL mark centered.

The mark is the exported vector, scaled to 525/1280 of the screen width so it keeps the cover proportion and does not sit in its own rectangle. The OS launch window uses the same black, with no bitmap behind the mark.

The screen stays while `GET /api/main/page` is in flight, then opens home. An error leaves the splash so the retry screen can show. If the answer is still missing after 5 seconds, the splash leaves anyway.
