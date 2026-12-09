% @tags: lexer, parser, command-syntax, quotes, escaping
% Command syntax vs parenthesized function call syntax, and quote escaping
% in single-quoted char vectors and double-quoted string scalars.

cmd_collect alpha beta -1 2+3;
out_cmd_args = ans;
out_cmd_arg_classes = { ...
    class(out_cmd_args{1}), ...
    class(out_cmd_args{2}), ...
    class(out_cmd_args{3}), ...
    class(out_cmd_args{4})};

cmd_collect 'hello world' plain_token;
out_cmd_quoted = ans;

out_fn_args = cmd_collect('alpha', 'beta', '-1', '2+3');
out_cmd_matches_fn = isequal(out_cmd_args, out_fn_args);

% Single-quote escaping (`''`) in char vectors vs double-quote (`""`) in strings:
out_char_esc = 'it''s a ''quoted'' word';
out_char_len = numel(out_char_esc);

out_str_esc = "say ""hi"" to ""MATLAB""";
out_str_len = strlength(out_str_esc);

out_single_quote_char = '''';
out_double_quote_str  = """";
out_quote_codes = [double(out_single_quote_char), double(char(out_double_quote_str))];

function res = cmd_collect(varargin)
    res = varargin;
end
