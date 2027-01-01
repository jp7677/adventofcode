shaderSrc = files([
  'day01.comp.glsl',
  'day02.comp.glsl',
  'day03.comp.glsl',
  'day04.comp.glsl',
  'day05.comp.glsl',
  'day06.comp.glsl',
  'day07.comp.glsl',
  'day08.comp.glsl',
])

src = files([
  'main.cpp',
  'day01.cpp',
  'day02.cpp',
  'day03.cpp',
  'day04.cpp',
  'day05.cpp',
  'day06.cpp',
  'day07.cpp',
  'day08.cpp',
])

shaders = []
foreach s : shaderSrc
  shaders += custom_target(
    s.full_path().underscorify() + '_part01',
    command : [glsllang, '-V', '--target-env', 'vulkan1.4', '@INPUT@', '-e' ,'part01', '--source-entrypoint', 'main', '-o',  '@OUTPUT@'],
    input : s,
    output : '@BASENAME@.part01.spv',
    build_subdir: 'shaders')
  shaders += custom_target(
    s.full_path().underscorify() + '_part02',
    command : [glsllang, '-V', '--target-env', 'vulkan1.4', '@INPUT@', '-e', 'part02', '--source-entrypoint', 'main', '-o',  '@OUTPUT@'],
    input : s,
    output : '@BASENAME@.part02.spv',
    build_subdir: 'shaders')
endforeach

exe = executable('aoc2026', [ src, shaders ],
  name_prefix         : '',
  dependencies        : [ vulkan_dep, glm_dep, lib_catch2, lib_catch2_main ],
  install             : true)
