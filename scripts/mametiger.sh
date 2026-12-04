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

	# Libretro mame build
	if [[ "$var" == "mametiger" || "$var" == "all" ]] && [[ "$bitness" == "64" ]]; then
	 cd $cur_wd
	  if [ ! -d "mame/" ]; then
		git clone --depth=1 https://github.com/libretro/mame.git mametiger
		if [[ $? != "0" ]]; then
		  echo " "
		  echo "There was an error while cloning the libretro mametiger git.  Is Internet active or did the git location change?  Stopping here."
		  exit 1
		 fi
		cp patches/mametiger-patch* mametiger/.
	  fi

	 cd mametiger/
	 
	 mametiger_patches=$(find *.patch)
	 
	 if [[ ! -z "$mametiger_patches" ]]; then
	  for patching in mametiger-patch*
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

	  make -f Makefile.libretro clean
	  make -f Makefile.libretro -j$(nproc)  \
	  platform=unix \
	  PTR64=1 \
	  TARGET=mame \
	  SUBTARGET=tiger \
	  SOURCES=src/mame/handheld/hh_sm510.cpp \
	  ARCHOPTS="-mcpu=cortex-a35" \
	  OPTIMIZE=3 \
	  NOWERROR=1 \
	  NO_USE_PORTAUDIO=1 \
	  NO_USE_MIDI=1 \
	  SYMBOLS=0

          if [[ $? != "0" ]]; then
                echo " "
                echo "There was an error while building the newest lr-mametiger core.  Stopping here."
                exit 1
          fi


	  strip tiger_libretro.so

	  if [ ! -d "../cores$(getconf LONG_BIT)/" ]; then
		mkdir -v ../cores$(getconf LONG_BIT)
	  fi

	  cp tiger_libretro.so ../cores$(getconf LONG_BIT)/mametiger_libretro.so

	  gitcommit=$(git log | grep -m 1 commit | cut -c -14 | cut -c 8-)
	  echo $gitcommit > ../cores$(getconf LONG_BIT)/mame_libretro.so.commit

	  echo " "
	  echo "mametiger_libretro.so has been created and has been placed in the rk3326_core_builds/cores$(getconf LONG_BIT) subfolder"
	fi
