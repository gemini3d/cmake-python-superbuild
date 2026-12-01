# installs Expat

if(find_expat)
  find_package(EXPAT)
  if(EXPAT_FOUND)
    set(expat_version ${EXPAT_VERSION})
    add_custom_target(expat)
    return()
  endif()
endif()

message(STATUS "Building Expat ${expat_version} from ${expat_url}")

set(expat_args
-DEXPAT_BUILD_DOCS:BOOL=false
-DEXPAT_BUILD_EXAMPLES:BOOL=false
-DEXPAT_BUILD_TESTS:BOOL=false
-DEXPAT_BUILD_TOOLS:BOOL=false
)

extproj_cmake(expat ${expat_url} "${expat_args}" "expat")
