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
TAG="5.0.4"

	# uzdoom Standalone build
	if [[ "$var" == "uzdoom" ]] && [[ "$bitness" == "64" ]]; then
	 chi_patch="no"
	 rg351v_patch="no"
	 cd $cur_wd

	  # Now we'll start the clone and build of uzdoom
	  if [ ! -d "uzdoom/" ]; then
		git clone --recursive https://github.com/UZDoom/uzdoom.git

		if [[ $? != "0" ]]; then
		  echo " "
		  echo "There was an error while cloning the uzdoom standalone git.  Is Internet active or did the git location change?  Stopping here."
		  exit 1
		fi
		cp patches/uzdoomsa-patch* uzdoom/.
	  else
		echo " "
		echo "A uzdoom subfolder already exists.  Stopping here to not impact anything in the folder that may be needed.  If not needed, please remove the uzdoom folder and rerun this script."
		echo " "
		exit 1
	  fi

	 # Ensure dependencies are installed and available
     neededlibs=( g++ make cmake libsdl2-dev git zlib1g-dev libbz2-dev libjpeg-dev libfluidsynth-dev libgme-dev libopenal-dev libmpg123-dev libsndfile1-dev libgtk-3-dev timidity nasm libgl1-mesa-dev tar libsdl1.2-dev libglew-dev )
     updateapt="N"
     for libs in "${neededlibs[@]}"
     do
          dpkg -s "${libs}" &>/dev/null
          if [[ $? != "0" ]]; then
           if [[ "$updateapt" == "N" ]]; then
            apt-get -y update
            updateapt="Y"
           fi
           apt-get -y install "${libs}"
           if [[ $? != "0" ]]; then
            echo " "
            echo "Could not install needed library ${libs}.  Stopping here so this can be reviewed."
            exit 1
           fi
          fi
     done

	 cd $cur_wd/uzdoom
	 git checkout $TAG
	 
	 uzdoomsa_patches=$(find *.patch)
	 
	 if [[ ! -z "$uzdoomsa_patches" ]]; then
	  for patching in uzdoomsa-patch*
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

         mkdir build
         cd build

         export CFLAGS="-O3 -march=armv8-a -mtune=cortex-a35 -fomit-frame-pointer -DNDEBUG"
         export CXXFLAGS="$CFLAGS"
         export LDFLAGS="-Wl,--as-needed"
         cmake -G Ninja \
               -DCMAKE_BUILD_TYPE=Release \
               -DCMAKE_INSTALL_PREFIX=/opt/uzdoom \
               -DCMAKE_EXPORT_COMPILE_COMMANDS=ON \
               -DCMAKE_C_FLAGS_RELEASE="$CFLAGS" \
               -DCMAKE_CXX_FLAGS_RELEASE="$CXXFLAGS" \
               -DCMAKE_EXE_LINKER_FLAGS="$LDFLAGS" \
               -DHAVE_GLES2=ON \
               -DHAVE_VULKAN=OFF \
               -DUSE_PCH=OFF \
               -DPK3_QUIET_ZIPDIR=ON \
               -DCMAKE_C_COMPILER_LAUNCHER=ccache \
               -DCMAKE_CXX_COMPILER_LAUNCHER=ccache \
               ..

         if [[ $? != "0" ]]; then
	   echo " "
	   echo "There was an error that occured while verifying the necessary dependancies to build the newest uzdoom standalone.  Stopping here."
           exit 1
         fi

         cmake --build . --parallel $(nproc)
         if [[ $? != "0" ]]; then
	   echo " "
	   echo "There was an error that occured while making the uzdoom standalone.  Stopping here."
           exit 1
         fi

         strip uzdoom

         if [ ! -d "../../uzdoom$bitness/" ]; then
	   mkdir -v ../../uzdoom$bitness
	 fi

	 cp uzdoom ../../uzdoom$bitness/uzdoom
	 cp *.pk3 ../../uzdoom$bitness/
         echo " "
         echo "The uzdoom executable file haa been created and been placed in the rk3326_core_builds/uzdoom$bitness subfolder"
	fi
