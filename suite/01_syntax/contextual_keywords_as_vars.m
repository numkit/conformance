% @tags: lexer, parser, contextual-keywords
% Outside classdef blocks, `properties`, `methods`, `events`, `enumeration`,
% and `arguments` are valid ordinary variable names in MATLAB.

properties = [10, 20, 30];
methods = properties * 2;
events = 7;
enumeration = methods(2) + events;
arguments = properties(end) - events;

out_vec = [methods, enumeration, arguments];
