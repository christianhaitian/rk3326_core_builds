#!/bin/bash

##################################################################
# Created by Christian Haitian for use to easily update          #
# various standalone emulators, libretro cores, and other        #
# various programs for the RK3326 platform for various Linux     #
# based distributions.                                           #
# See the LICENSE.md file at the top-level directory of this     #
# repository.                                                    #
##################################################################

cur_wd="$PWD"
bitness="$(getconf LONG_BIT)"
tag="release-3.4.20"
extension="0.4.20"

if [[ $bitness == "32" ]]; then
  INSTALL_FOLDER="/usr/lib/arm-linux-gnueabihf"
else
  INSTALL_FOLDER="/usr/lib/aarch64-linux-gnu"
fi
	# sdl3 Standalone Build
	if [[ "$var" == "sdl3" ]]; then
	 cd $cur_wd

	  # Now we'll start the clone and build process of sdl3
	  if [ ! -d "SDL3/" ]; then
		git clone --recursive https://github.com/libsdl-org/SDL.git SDL3
		if [[ $? != "0" ]]; then
		  echo " "
		  echo "There was an error while cloning the sdl3 standalone git.  Is Internet active or did the git location change?  Stopping here."
		  exit 1
		fi
		cp patches/sdl3-patch* SDL3/.
	  else
		echo " "
		echo "A sdl3 subfolder already exists.  Stopping here to not impact anything in the folder that may be needed.  If not needed, please remove the sdl3 folder and rerun this script."
		echo " "
		exit 1
	  fi

	 cd SDL3
	 git checkout ${tag}

	 sdl3_patches=$(find *.patch)
	 
	 if [[ ! -z "$sdl3_patches" ]]; then
	  for patching in sdl3-patch*
	  do
		   patch -Np1 < "$patching"
		   if [[ $? != "0" ]]; then
			echo " "
			echo "There was an error while applying $patching.  Stopping here."
			exit 1
		   fi
		   rm "$patching"
	  done
	 fi

     #sed -i "s| -lrga||g" CMakeLists.txt

        #if [[ $bitness == "32" ]]; then
        # ./autogen.sh
        # ./configure --host=arm-linux-gnueabihf \
        # --enable-video-kmsdrm \
        # --disable-video-x11 \
        # --disable-video-rpi \
        # --disable-video-wayland \
        # --disable-video-vulkan
       #else
         mkdir build
         cd build
         export CFLAGS="${CFLAGS} -O2 -march=armv8-a+crc -mtune=cortex-a35 -fomit-frame-pointer"
         export CXXFLAGS="${CFLAGS}"
         cmake .. \
	  -DCMAKE_BUILD_TYPE=Release \
	  -DSDL_SHARED=ON -DSDL_STATIC=ON -DSDL_UNIX_CONSOLE_BUILD=ON \
	  -DSDL_TEST_LIBRARY=OFF -DSDL_TESTS=OFF -DSDL_INSTALL_TESTS=OFF -DSDL_EXAMPLES=OFF \
	  -DSDL_ALSA=ON -DSDL_ALSA_SHARED=ON \
	  -DSDL_JACK=OFF -DSDL_PIPEWIRE=OFF \
	  -DSDL_PULSEAUDIO=ON -DSDL_PULSEAUDIO_SHARED=ON \
	  -DSDL_SNDIO=OFF -DSDL_OSS=OFF -DSDL_DISKAUDIO=OFF -DSDL_DUMMYAUDIO=OFF \
	  -DSDL_X11=OFF -DSDL_WAYLAND=OFF -DSDL_VULKAN=ON -DSDL_VIVANTE=OFF \
	  -DSDL_OPENGL=OFF -DSDL_OPENGLES=ON \
	  -DSDL_KMSDRM=ON -DSDL_KMSDRM_SHARED=ON -DSDL_ROCKCHIP=ON \
	  -DSDL_HIDAPI=ON -DSDL_HIDAPI_JOYSTICK=ON \
	  -DSDL_LIBUDEV=ON -DSDL_DBUS=OFF -DSDL_IBUS=OFF \
	  -DSDL_PTHREADS=ON -DSDL_PTHREADS_SEM=ON \
	  -DSDL_LIBC=ON -DSDL_GCC_ATOMICS=ON \
	  -DSDL_RPATH=OFF
       #fi

	  make -j$(nproc)
	  #make install

	  if [[ $? != "0" ]]; then
		echo " "
		echo "There was an error while building sdl3 at commit $commit.  Stopping here."
		exit 1
	  fi

      #if [[ $bitness == "32" ]]; then
	  #   strip build/.libs/libsdl3-2.0.so.0.*
	  #else
	     strip libSDL3.so.${extension}
	  #fi

	  if [ ! -d "$cur_wd/sdl3-$bitness/" ]; then
		mkdir -v $cur_wd/sdl3-$bitness
	  fi

      #if [[ $bitness == "32" ]]; then
	  #   cp build/.libs/libsdl3-2.0.so.0.* $cur_wd/sdl3-$bitness/.
	  #else
	     cp libSDL3.so.${extension} $cur_wd/sdl3-$bitness/.
	  #fi

	  echo " "
	  echo "sdl $(git describe --tags | cut -c 9-) has been created and has been placed in the rk3326_core_builds/sdl3-$bitness subfolder"
	fi
