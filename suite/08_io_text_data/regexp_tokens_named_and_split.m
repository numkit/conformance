% SPDX-License-Identifier: 0BSD
% @expect: ok
% @tags: regexp, regexpi, tokens, named-tokens, split

str = 'Events: 2025-03-14 and 2026-11-09 confirmed';
pat = '(?<year>\d{4})-(?<month>\d{2})-(?<day>\d{2})';

% Start and end indices
[s_idx, e_idx] = regexp(str, pat);
out_start_idx = s_idx;
out_end_idx = e_idx;

% Full matches, capture tokens, and named-token struct array
out_matches = regexp(str, pat, 'match');
out_tokens = regexp(str, pat, 'tokens');
out_names = regexp(str, pat, 'names');

% Single first match with 'once'
[m_once, tok_once, nm_once] = regexp(str, pat, 'match', 'tokens', 'names', 'once');
out_match_once = m_once;
out_tok_once = tok_once;
out_name_once = nm_once;

% Delimiter splitting including consecutive delimiters
out_split = regexp('a,b;  c,,d', '[,;]\s*', 'split');

% Case-insensitive matching via regexpi
out_icase_idx = regexpi('AbC abc ABC', 'abc');
out_icase_matches = regexpi('Err:WARN:err:Info:warn', 'err|warn', 'match');
