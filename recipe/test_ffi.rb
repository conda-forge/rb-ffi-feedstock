require "ffi"

module LibC
  extend FFI::Library
  ffi_lib FFI::Library::LIBC
  callback :compare, [:pointer, :pointer], :int
  attach_function :strlen, [:string], :size_t
  attach_function :snprintf, [:pointer, :size_t, :string, :varargs], :int
  attach_function :qsort, [:pointer, :size_t, :size_t, :compare], :void
end

abort "wrong version" unless FFI::VERSION == Gem.loaded_specs["ffi"].version.to_s
abort "call" unless LibC.strlen("conda") == 5

buffer = FFI::MemoryPointer.new(:char, 16)
LibC.snprintf(buffer, 16, "%d", :int, 42)
abort "varargs" unless buffer.read_string == "42"

numbers = FFI::MemoryPointer.new(:int, 3).write_array_of_int([3, 1, 2])
LibC.qsort(numbers, 3, 4, ->(a, b) { a.read_int <=> b.read_int })
abort "callback" unless numbers.read_array_of_int(3) == [1, 2, 3]
