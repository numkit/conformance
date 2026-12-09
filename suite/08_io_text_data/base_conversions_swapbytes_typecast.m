% SPDX-License-Identifier: 0BSD
% @expect: ok
% @tags: dec2hex, hex2dec, dec2bin, bin2dec, dec2base, base2dec, swapbytes, typecast

% Hexadecimal and binary text conversions
out_d2h_scalar = dec2hex(255);
out_d2h_pad = dec2hex(255, 4);
out_d2h_vec = dec2hex([10, 255, 4096]);
out_h2d = hex2dec({'000A', 'FF', '1000', 'deadbeef'});

out_d2b_pad = dec2bin(42, 8);
out_d2b_vec = dec2bin([1, 5, 8]);
out_b2d = bin2dec({'00101010', '11111111', '0'});

% Arbitrary radix conversions (base 36 and base 7)
out_d2base36 = dec2base(1295, 36);
out_d2base36_pad = dec2base(35, 36, 4);
out_base36_2d = base2dec({'Z', 'ZZ', '100', 'MATLAB'}, 36);
out_base7_rt = base2dec(dec2base(343, 7), 7);

% Endian byte reversal via swapbytes
u16_swapped = swapbytes(uint16(0x1234));
u32_swapped = swapbytes(uint32(0x12345678));
out_swap_u16 = u16_swapped;
out_swap_u16_ok = (u16_swapped == uint16(0x3412));
out_swap_u32 = u32_swapped;
out_swap_u32_ok = (u32_swapped == uint32(0x78563412));
out_swap_i64_rt = swapbytes(swapbytes(int64(-123456789012345)));

% IEEE-754 and integer bit-pattern reinterpretation via typecast
tc_1p5 = typecast(uint64(hex2dec('3FF8000000000000')), 'double');
out_tc_1p5 = tc_1p5;
out_tc_1p5_exact = (tc_1p5 == 1.5);
out_tc_u8_to_u16 = typecast(uint8([1, 0, 2, 0, 3, 0, 4, 0]), 'uint16');
out_tc_u16_to_u8 = typecast(uint16([0x0102, 0x0304]), 'uint8');
out_tc_single_rt = typecast(typecast(single([1.25, -2.5, 0.0]), 'uint32'), 'single');
