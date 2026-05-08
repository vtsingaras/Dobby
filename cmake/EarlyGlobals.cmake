# Early global definitions.
# Put anything here needed for the toolchain
# and include this file before calling project()

# The Processor
if(CMAKE_SYSTEM_PROCESSOR MATCHES "amd64.*|x86_64.*|AMD64.*|x64.*")
  set(PROCESSOR.X86_64 1)
elseif(CMAKE_SYSTEM_PROCESSOR MATCHES "i686.*|i386.*|x86.*|amd64.*|AMD64.*")
  set(PROCESSOR.X86 1)
elseif(CMAKE_SYSTEM_PROCESSOR MATCHES "^arm64.*")
  set(PROCESSOR.AARCH64 1)
elseif(CMAKE_SYSTEM_PROCESSOR MATCHES "^(aarch64.*|AARCH64.*)")
  set(PROCESSOR.AARCH64 1)
elseif(CMAKE_SYSTEM_PROCESSOR MATCHES "^(arm.*|ARM.*)")
  set(PROCESSOR.ARM 1)
elseif(CMAKE_SYSTEM_PROCESSOR MATCHES "^(powerpc|ppc)64le")
  message(STATUS "NOT SUPPORT ${CMAKE_SYSTEM_PROCESSOR}")
  set(PROCESSOR.PPC64LE 1)
elseif(CMAKE_SYSTEM_PROCESSOR MATCHES "^(powerpc|ppc)64")
  message(STATUS "NOT SUPPORT ${CMAKE_SYSTEM_PROCESSOR}")
  set(PROCESSOR.PPC64 1)
else()
  message (FATAL_ERROR "Processor ${CMAKE_SYSTEM_PROCESSOR} not configured")
endif()

# The System
if(CMAKE_SYSTEM_NAME MATCHES "^Android")
  set(SYSTEM.Android 1)
elseif(CMAKE_SYSTEM_NAME MATCHES "^Windows")
  set(SYSTEM.Windows 1)
elseif(CMAKE_SYSTEM_NAME MATCHES "^Linux")
  set(SYSTEM.Linux 1)
elseif(CMAKE_SYSTEM_NAME MATCHES "^iOS")
  set(SYSTEM.iOS 1)
  set(SYSTEM.Darwin 1)
elseif(CMAKE_SYSTEM_NAME MATCHES "^macOS")
  set(SYSTEM.macOS 1)
  set(SYSTEM.Darwin 1)
elseif(CMAKE_SYSTEM_NAME MATCHES "^Darwin")
  # CMake's CMAKE_SYSTEM_NAME=Darwin is the historic default and used to
  # imply iOS for arm64 (back when no Apple Silicon Macs existed). Today
  # arm64 Darwin almost always means Apple Silicon macOS, not iOS — so
  # check several signals before falling through to the iOS heuristic:
  # an explicit OSX deployment target, an OSX sysroot, or a Darwin host
  # without an iPhone-flavoured sysroot.
  #
  # Note: we set SYSTEM.macOS=1 but leave CMAKE_SYSTEM_NAME=Darwin alone
  # — CMake doesn't ship a Platform/macOS.cmake module, so overriding the
  # name confuses the platform-info loader and the linker drops back to
  # Linux-style outputs (libdobby.so etc.).
  if(DEFINED CMAKE_OSX_DEPLOYMENT_TARGET OR
     CMAKE_OSX_SYSROOT MATCHES "MacOSX" OR
     (CMAKE_HOST_SYSTEM_NAME STREQUAL "Darwin" AND NOT CMAKE_OSX_SYSROOT MATCHES "iPhone"))
    set(SYSTEM.macOS 1)
  elseif(PROCESSOR.AARCH64 OR PROCESSOR.ARM)
    set(CMAKE_SYSTEM_NAME "iOS")
    set(SYSTEM.iOS 1)
  elseif(PROCESSOR.X86 OR PROCESSOR.X86_64)
    set(SYSTEM.macOS 1)
  endif()
  set(SYSTEM.Darwin 1)
else()
  message (FATAL_ERROR "System ${CMAKE_SYSTEM_NAME} not configured")
endif()

if (SYSTEM.Windows)
    if (CMAKE_HOST_SYSTEM_NAME MATCHES "CYGWIN" OR CMAKE_HOST_SYSTEM_NAME MATCHES "MSYS")
        if (PROCESSOR.X86_64)
            set(CMAKE_TOOLCHAIN_FILE "cmake/mingw64-x86_64.toolchain.cmake")
        else()
            message (FATAL_ERROR "Windows cross-compilation toolchain for processor ${CMAKE_SYSTEM_PROCESS} not configured")
        endif()
    endif()
endif()