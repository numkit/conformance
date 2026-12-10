% SPDX-License-Identifier: 0BSD
% @bench: true
% @tol: 1e-5
% @tags: workflow, audio, hz2mel, melSpectrogram, mfcc, gtcc, audioDelta, spectralCentroid, pitch, audiowrite
% End-to-end audio feature extraction & PCM I/O workflow: psychoacoustic scale
% roundtrips, mel-spectrogram & MFCC/GTCC + delta cepstra, spectral descriptors,
% harmonic F0 pitch tracking, and 16-bit WAV lossless serialization roundtrip.

fs = 16000;
N  = 4096; % 256 ms voiced harmonic vowel-like signal (F0 = 200 Hz)
t  = (0:N-1)' / fs;

f0 = 200.0;
audio_sig = 0.55 * sin(2*pi*f0*t) + 0.25 * sin(2*pi*2*f0*t + 0.2) + ...
            0.12 * sin(2*pi*3*f0*t + 0.5) + 0.06 * sin(2*pi*4*f0*t);

% 1. Psychoacoustic frequency & loudness scale inversions
f_grid = [100, 440, 1000, 4000, 8000];
out_mel_rt_err  = max(abs(mel2hz(hz2mel(f_grid)) - f_grid));
out_bark_rt_err = max(abs(bark2hz(hz2bark(f_grid)) - f_grid));
out_erb_rt_err  = max(abs(erb2hz(hz2erb(f_grid)) - f_grid));
phons = [40, 60, 80];
out_sone_rt_err = max(abs(sone2phon(phon2sone(phons)) - phons));

% 2. Mel-spectrogram, MFCC, GTCC & delta dynamics
win = hamming(512, 'periodic');
ovl = 256;
[S_mel, F_mel, T_mel] = melSpectrogram(audio_sig, fs, 'Window', win, 'OverlapLength', ovl, 'NumBands', 26);
[c_mfcc, d_mfcc, dd_mfcc] = mfcc(audio_sig, fs, 'Window', win, 'OverlapLength', ovl, 'NumCoeffs', 13);
c_gtcc = gtcc(audio_sig, fs, 'Window', win, 'OverlapLength', ovl, 'NumCoeffs', 13);
d_manual = audioDelta(c_mfcc, 9);

out_mel_shape       = size(S_mel);
out_mfcc_shape      = size(c_mfcc);
out_gtcc_shape      = size(c_gtcc);
out_delta_consistency = max(abs(d_mfcc(:) - d_manual(:)));

% 3. Spectral descriptors & pitch / harmonicity estimation
cent = spectralCentroid(audio_sig, fs, 'Window', win, 'OverlapLength', ovl);
flat = spectralFlatness(audio_sig, fs, 'Window', win, 'OverlapLength', ovl);
roll = spectralRolloffPoint(audio_sig, fs, 'Window', win, 'OverlapLength', ovl);
f0_est = pitch(audio_sig, fs, 'Method', 'NCF', 'Range', [80, 400]);
hr_est = harmonicRatio(audio_sig, fs, 'Window', win, 'OverlapLength', ovl);

out_mean_centroid = mean(cent);
out_tonal_flat    = mean(flat) < 0.05; % strongly tonal => very low spectral flatness
out_roll_gt_cent  = all(roll >= cent);
out_f0_err_hz     = abs(median(f0_est) - f0);
out_hr_high       = mean(hr_est) > 0.90;

% 4. Temporary 16-bit PCM WAV roundtrip
wav_tmp = [tempname(), '.wav'];
audiowrite(wav_tmp, audio_sig, fs, 'BitsPerSample', 16);
[y_wav, fs_wav] = audioread(wav_tmp);
info_wav = audioinfo(wav_tmp);
if exist(wav_tmp, 'file') == 2
    delete(wav_tmp);
end

out_wav_meta = [fs_wav, info_wav.NumChannels, info_wav.TotalSamples, info_wav.BitsPerSample];
out_wav_qerr = max(abs(y_wav - audio_sig)) < (2.0 / 32768.0);
