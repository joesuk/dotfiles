/* See LICENSE file for copyright and license details. */
/* Default settings; can be overriden by command line. */

static int topbar = 1;                      /* -b  option; if 0, dmenu appears at bottom     */
/* -fn option overrides fonts[0]; default X11 font or font set */
static const char *fonts[] = {
	"Geist Mono:size=15",
	"NotoColorEmoji:pixelsize=15:antialias=true:autohint=true"
};
static const unsigned int bgalpha = OPAQUE; /* was 0xe0; Windows 95 menus are solid */
static const unsigned int fgalpha = OPAQUE;
static const char *prompt      = NULL;      /* -p  option; prompt to the left of input field */
//static const char *colors[SchemeLast][2] = {
	///*     fg         bg       */
	//[SchemeNorm] = { "#abb2bf", "#6E5676" },
	//[SchemeSel] = { "#6943ff", "#D87B90" },
	//[SchemeOut] = { "#000000", "#00ffff" },
//};
//static const unsigned int alphas[SchemeLast][2] = {
	///*		fgalpha		bgalphga	*/
	//[SchemeNorm] = { fgalpha, bgalpha },
	//[SchemeSel] = { fgalpha, bgalpha },
	//[SchemeOut] = { fgalpha, bgalpha },
//};

static const char *colors[SchemeLast][2] = {
	/*     fg         bg       */
	[SchemeNorm] = { "#000000", "#c0c0c0" }, // normal: black on Windows 95 gray
	[SchemeSel]  = { "#ffffff", "#000080" }, // selected: white on navy, like a menu highlight
	[SchemeOut]  = { "#ffffff", "#008080" }, // output: white on desktop teal
};

static const unsigned int alphas[SchemeLast][2] = {
	/*       fgalpha   bgalpha */
	[SchemeNorm] = { fgalpha, bgalpha },
	[SchemeSel]  = { fgalpha, bgalpha },
	[SchemeOut]  = { fgalpha, bgalpha },
};
/* -l option; if nonzero, dmenu uses vertical list with given number of lines */
static unsigned int lines      = 0;

/*
 * Characters not considered part of a word while deleting words
 * for example: " /?\"&[]"
 */
static const char worddelimiters[] = " ";

