# skyyframe: Hyprland plugin, pixel-art window frames. Built by skyyhyprplugins.
CXXFLAGS ?= -O2
CXXFLAGS += -shared -fPIC -std=c++2b -Wall
ifeq ($(CXX),g++)
    EXTRA_FLAGS = --no-gnu-unique
endif

all:
	$(CXX) $(CXXFLAGS) $(LDFLAGS) $(EXTRA_FLAGS) main.cpp frame.cpp -o skyyframe.so `pkg-config --cflags pixman-1 libdrm hyprland pangocairo libinput libudev wayland-server xkbcommon`

clean:
	rm -f ./skyyframe.so
