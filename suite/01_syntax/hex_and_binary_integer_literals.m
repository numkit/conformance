% @tags: lexer, numeric-literals, hex, binary, integers, twos-complement
% R2019b+ hexadecimal (`0x...`) and binary (`0b...`) integer literals,
% automatic smallest-unsigned sizing, and signed/unsigned suffixes
% (`s8..s64`, `u8..u64`) using two's-complement bit patterns.

% Unsuffixed literals choose the smallest unsigned integer type holding the value:
out_hex_u8  = 0xFF;         % uint8(255)
out_hex_u16 = 0x100;        % uint16(256)
out_bin_u8  = 0b10100101;   % uint8(165)

% Explicit signed and unsigned suffixes (`s8`, `s16`, `u32`, `u64`):
out_s8_pos      = 0x7Fs8;          % int8(127)
out_s16_128     = 0x80s16;         % int16(128)
out_s16_255     = 0xFFs16;         % int16(255)
out_s8_neg1     = 0xFFs8;          % int8(-1) via two's-complement bit pattern
out_s8_min      = 0x80s8;          % int8(-128) via two's-complement bit pattern
out_bin_s8_neg1 = 0b11111111s8;    % int8(-1)
out_u64_big     = 0x100000000u64;  % uint64(4294967296)

% Uppercase `0X` / `0B` prefixes:
out_u32_upper = 0X00010000u32;     % uint32(65536)
out_bin_upper = 0B00001111u16;     % uint16(15)

% Verification of exact two's-complement identities and array concatenation:
out_twos_comp_eq = [ ...
    0xFFs8 == int8(-1), ...
    0b11111111s8 == int8(-1), ...
    0x80s8 == int8(-128), ...
    0x7Fs8 == int8(127), ...
    0x100000000u64 == uint64(4294967296)];

out_hex_row = [0x01, 0x10, 0xFF];
