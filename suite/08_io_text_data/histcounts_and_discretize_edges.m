% SPDX-License-Identifier: 0BSD
% @expect: ok
% @tags: histcounts, discretize, binning, normalization

% Boundary semantics: [e_k, e_{k+1}) left-closed, except final bin [e_{m-1}, e_m] closed on both ends
edges = [0, 10, 20, 30];
x = [-0.001, 0, 5, 9.999, 10, 15, 20, 25, 30, 30.001, NaN];

[N, edges_out, hc_bins] = histcounts(x, edges);
out_counts = N;
out_edges = edges_out;
out_hc_bins = hc_bins;

% Normalization modes ('probability', 'cdf', and non-uniform 'pdf')
out_prob = histcounts(x, edges, 'Normalization', 'probability');
out_cdf = histcounts(x, edges, 'Normalization', 'cdf');
out_pdf_nonunif = histcounts([1, 4, 12, 22, 35], [0, 10, 20, 40], 'Normalization', 'pdf');

% discretize bin indices (NaN outside [edges(1), edges(end)] or for NaN) and mapped values
bins = discretize(x, edges);
out_disc_bins = bins;
out_disc_outside_nan = isnan(bins);
out_disc_mapped = discretize(x, edges, [100, 200, 300]);
