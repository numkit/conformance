% @tags: integer, int8, int16, int32, int64, uint8, uint16, uint32, uint64, bitops, idivide, typecast
% All 8 integer widths, range bounds, `idivide` rounding modes, bitwise ops,
% and `cast` (saturating value conversion) vs `typecast` (bit reinterpretation).

out_signed_bounds = struct( ...
    'i8',  [intmin('int8'),  intmax('int8')], ...
    'i16', [intmin('int16'), intmax('int16')], ...
    'i32', [intmin('int32'), intmax('int32')], ...
    'i64', [intmin('int64'), intmax('int64')]);

out_unsigned_bounds = struct( ...
    'u8',  [intmin('uint8'),  intmax('uint8')], ...
    'u16', [intmin('uint16'), intmax('uint16')], ...
    'u32', [intmin('uint32'), intmax('uint32')], ...
    'u64_min', intmin('uint64'), ...
    'u64_hi',  bitshift(uint64(1), 62) + uint64(12345));

out_u64_max_str   = string(intmax('uint64'));
out_u64_max_check = (intmax('uint64') - bitshift(uint64(1), 63)) == (bitshift(uint64(1), 63) - uint64(1));

% `idivide` across all four rounding modes on positive and negative dividends:
num = int32([-8, -7, -5, -1, 1, 5, 7, 8]);
den = int32(3);
out_idiv_fix   = idivide(num, den, 'fix');
out_idiv_floor = idivide(num, den, 'floor');
out_idiv_ceil  = idivide(num, den, 'ceil');
out_idiv_round = idivide(num, den, 'round');

% Bitwise operations:
x16 = uint16(240);  % 0x00F0
y16 = uint16(170);  % 0x00AA
out_bitand   = bitand(x16, y16);
out_bitor    = bitor(x16, y16);
out_bitxor   = bitxor(x16, y16);
out_bitcmp8  = bitcmp(uint8(240));
out_bitshift = [bitshift(uint16(3), 5), bitshift(uint16(255), -3)];
out_bitget   = bitget(uint8(13), 1:8); % 13 = 0b00001101
out_bitset   = [bitset(uint8(13), 2, 1), bitset(uint8(13), 3, 0)];

% `cast` saturates negative values to 0 for unsigned targets; `typecast` preserves bits:
neg16 = int16(-5);
out_cast_u16     = cast(neg16, 'uint16');     % 0
out_typecast_u16 = typecast(neg16, 'uint16'); % 65531 (0xFFFB)
out_typecast_dbl = typecast(1.0, 'uint64');   % 0x3FF0000000000000 = 4607182418800017408
out_typecast_i32 = typecast(int32(-1), 'uint32'); % 4294967295
