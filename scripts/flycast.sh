#!/bin/bash

##################################################################
# Created by Christian Haitian for use to easily update          #
# various libretro core emulators, libretro cores, and other        #
# various programs for the RK3326 platform for various Linux     #
# based distributions.                                           #
# See the LICENSE.md file at the top-level directory of this     #
# repository.                                                    #
##################################################################

cur_wd="$PWD"
bitness="$(getconf LONG_BIT)"
TAG="v2.7"

	# flycast libretro core build
	if [[ "$var" == "flycast" || "$var" == "all" ]] && [[ "$bitness" == "64" ]]; then
	 cd $cur_wd
	  if [ ! -d "flycastlr/" ]; then
		git clone --depth 1 --branch ${TAG} https://github.com/flyinghead/flycast.git flycastlr
		if [[ $? != "0" ]]; then
		  echo " "
		  echo "There was an error while cloning the flycast libretro core git.  Is Internet active or did the git location change?  Stopping here."
		  exit 1
		 fi
		cp patches/flycast-patch* flycastlr/.
	  fi

	 cd flycastlr/
         git submodule update --init --recursive --depth 1
	 rm -rf core/deps/glslang
	 git clone -q https://github.com/KhronosGroup/glslang.git core/deps/glslang
	 git -C "core/deps/glslang" checkout -q "$(git -C . ls-tree HEAD core/deps/glslang | awk '{print $3}')"
	 git clone -q https://github.com/stenzek/soundtouch.git core/deps/soundtouch
	 git -C "core/deps/soundtouch" checkout -q b281fda49645c158c2085e1f2e0c3b82c84379ac
 
	 flycast_patches=$(find *.patch)
	 
	 if [[ ! -z "$flycast_patches" ]]; then
	  for patching in flycast-patch*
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

      #if [[ "$0" != *"builds-alt"* ]]; then
        #update-alternatives --set gcc "/usr/bin/gcc-14"
        #update-alternatives --set g++ "/usr/bin/g++-14"
      #fi

	  cd ..
	  mkdir flycastlr-build
	  cd flycastlr-build

          export CC="$(command -v clang)"
          export CXX="$(command -v clang++)"

          xz -dc "${cur_wd}/pgo/flycast-${TAG}.profdata.xz" > "${cur_wd}/flycastlr/flycast.profdata"

          CFLAGS="-O3 -mcpu=cortex-a35+crc+crypto -mno-outline-atomics -fno-plt -fno-strict-aliasing -flto=thin"
          CFLAGS+=" -fprofile-use=${cur_wd}/flycastlr/flycast.profdata -mllvm -static-func-full-module-prefix=false"
          CFLAGS+=" -Wno-profile-instr-unprofiled -Wno-profile-instr-out-of-date -Wno-backend-plugin"
          export CFLAGS
	  export CXXFLAGS="${CFLAGS}"
          export LDFLAGS="-fuse-ld=lld"

	  cmake -S ../flycastlr \
	    -DCMAKE_RULE_MESSAGES=OFF \
	    -DCMAKE_VERBOSE_MAKEFILE:BOOL=ON \
	    -DCMAKE_BUILD_TYPE="Release" \
	    -DLIBRETRO=ON \
	    -DCMAKE_AR="$(clang -print-prog-name=llvm-ar)" \
	    -DCMAKE_RANLIB="$(clang -print-prog-name=llvm-ranlib)" \
	    -DCMAKE_C_COMPILER_TARGET=aarch64-linux-gnu \
	    -DCMAKE_CXX_COMPILER_TARGET=aarch64-linux-gnu \
	    -DARCHITECTURE=arm64 \
	    -DUSE_HOST_LIBZIP=OFF \
	    -DUSE_PULSEAUDIO=OFF \
	    -DUSE_OPENMP=OFF \
	    -DUSE_VULKAN=ON \
	    -DUSE_GLES2=OFF \
	    -DUSE_LIBAO=OFF \
	    -DUSE_ALSA=OFF \
	    -DUSE_LUA=OFF \
	    -DUSE_BREAKPAD=OFF \
	    -DCMAKE_DISABLE_FIND_PACKAGE_MiniUPnPc=ON \
	    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
	    -DUSE_GLES=ON -B .
	  
	  make -j$(nproc)

	  if [[ $? != "0" ]]; then
	    #if [[ "$0" != *"builds-alt"* ]]; then
	       #update-alternatives --set gcc "/usr/bin/gcc-12"
	       #update-alternatives --set g++ "/usr/bin/g++-12"
	       #unset CPLUS_INCLUDE_PATH
	    #fi
		echo " "
		echo "There was an error while building the newest flycast libretro core emulator.  Stopping here."
		exit 1
	  fi

      #if [[ "$0" != *"builds-alt"* ]]; then
        #update-alternatives --set gcc "/usr/bin/gcc-12"
	#update-alternatives --set g++ "/usr/bin/g++-12"
	#unset CPLUS_INCLUDE_PATH
      #fi

	  strip flycast_libretro.so

	  if [ ! -d "../cores$(getconf LONG_BIT)/" ]; then
		mkdir -v ../cores$(getconf LONG_BIT)
	  fi

	  cp flycast_libretro.so ../cores$(getconf LONG_BIT)/.

	  echo " "
	  echo "Flycast libretro core has been created and has been placed in the rk3326_core_builds/flycastsa-$(getconf LONG_BIT) subfolder"
	fi
