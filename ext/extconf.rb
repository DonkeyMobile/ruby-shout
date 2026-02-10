require 'mkmf'

$CFLAGS += ' -DRUBY_1_9_x'

if have_func('rb_thread_blocking_region')
  $CFLAGS += " -DHAVE_RB_THREAD_BLOCKING_REGION"
end

# Use pkg-config if available, otherwise search common paths
homebrew_prefix = `brew --prefix 2>/dev/null`.strip
search_paths = ["/usr", "/usr/local"]
search_paths.unshift(homebrew_prefix) unless homebrew_prefix.empty?

if pkg_config("shout")
  # pkg-config found it, flags already set
else
  search_paths.each do |path|
    dir_config("shout", "#{path}/include", "#{path}/lib")
  end
end

have_library("ogg", "oggpack_writeinit")
have_library("vorbis", "vorbis_dsp_clear")
have_library("pthread", "pthread_create")
if find_library("shout", "shout_init", *search_paths) and have_header("shout/shout.h")
  create_makefile("shout_ext")
else
  print "*** ERROR: need to have libshout and shout/shout.h to compile this module\n"
end
