

SRCS_GAME := src/main.o src/logomode.o src/FrontEndMode.o\
			src/guicontrols.o src/gamebase.o \
			src/frontendwindows.o src/gameoverwindow.o src/MainMode.o \
			src/savedata.o src/servercomms.o\
			src/transitionwindow.o \
			src/ft/ftgame.o src/ft/ftwindow.o src/ft/ftscoring.o\
			src/rh/rhgame.o src/rh/rhwindow.o\
			src/wm/wmgame.o src/wm/wmwindow.o src/wm/wmendlevel.o src/wm/wmtrialdata.o\
			src/cc/ccgame.o src/cc/ccwindow.o\
			src/cd/cdgame.o src/cd/cdwindow.o\
			src/particleeffects.o src/messages.o\
			src/Transform3DView.o src/scorecounter.o
			

INCLUDE_GAME := -Isrc -Isrc/ft -Isrc/ab -Isrc/rh -Isrc/wm


