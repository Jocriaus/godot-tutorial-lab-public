// The neighbours an outline looks at, as steps in pixels from a pixel: the
// four beside it, then the four diagonals. Write `#define OUTLINE_CORNERS`
// before including this file to count the diagonals too, which gives the
// outline square corners.
#ifdef OUTLINE_CORNERS
const int OUTLINE_NEIGHBOURS = 8;
#else
const int OUTLINE_NEIGHBOURS = 4;
#endif
const vec2 OUTLINE_OFFSETS[8] = vec2[](
		vec2(1.0, 0.0), vec2(-1.0, 0.0), vec2(0.0, 1.0), vec2(0.0, -1.0),
		vec2(1.0, 1.0), vec2(-1.0, -1.0), vec2(1.0, -1.0), vec2(-1.0, 1.0));

// Whether an outline belongs on a pixel: it is empty itself (alpha `here`)
// and its neighbours' alphas, added up in `beside`, show one that is filled.
bool on_outline(float here, float beside) {
	return here < 0.5 && beside > 0.5;
}
