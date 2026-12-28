function results = matriflow_equations(feedNames, componentNames, outletName)
% MatriFlow - Explainable Material Balance Equation Generator
% Version 1.0
%
% Purpose:
% Generate total and component material balance equations
% for a multi-feed mixer.
%
% Inputs:
% feedNames      - Cell array of feed stream names
% componentNames - Cell array of component names
% outletName     - Outlet stream name
%
% Outputs:
% results.totalEquation
% results.componentEquations
% results.explanations
% results.variables
% results.equationCount
%
% Limitation:
% Generates equation text only. Does not solve equations.

    % Validate feed names
    if ~iscell(feedNames) || isempty(feedNames)
        error('MatriFlow:InvalidFeeds', ...
            'Feed names must be a nonempty cell array.');
    end

    % Validate component names
    if ~iscell(componentNames) || isempty(componentNames)
        error('MatriFlow:InvalidComponents', ...
            'Component names must be a nonempty cell array.');
    end

    % Validate outlet name
    if ~ischar(outletName) || isempty(outletName) || ...
            ~isrow(outletName) || ~isvarname(outletName)
        error('MatriFlow:InvalidOutlet', ...
            'Outlet name must be a valid MATLAB identifier.');
    end

    % Validate every feed name
    for i = 1:numel(feedNames)
        if ~ischar(feedNames{i}) || isempty(feedNames{i}) || ...
                ~isrow(feedNames{i}) || ~isvarname(feedNames{i})
            error('MatriFlow:InvalidFeedName', ...
                'Every feed name must be a valid MATLAB identifier.');
        end
    end

    % Validate every component name
    for i = 1:numel(componentNames)
        if ~ischar(componentNames{i}) || ...
                isempty(componentNames{i}) || ...
                ~isrow(componentNames{i}) || ...
                ~isvarname(componentNames{i})
            error('MatriFlow:InvalidComponentName', ...
                'Every component name must be a valid MATLAB identifier.');
        end
    end

    % Ensure names are unique
    allStreamNames = [feedNames, {outletName}];

    if numel(unique(allStreamNames)) ~= numel(allStreamNames)
        error('MatriFlow:DuplicateStreamNames', ...
            'Feed and outlet stream names must be unique.');
    end

    if numel(unique(componentNames)) ~= numel(componentNames)
        error('MatriFlow:DuplicateComponentNames', ...
            'Component names must be unique.');
    end

    % Generate total material balance equation
    feedTerms = cell(1, numel(feedNames));

    for i = 1:numel(feedNames)
        feedTerms{i} = ['F_' feedNames{i}];
    end

    totalEquation = ['F_' outletName ' = ' ...
        strjoin(feedTerms, ' + ')];

    % Generate component material balance equations
    componentEquations = cell(1, numel(componentNames));
    explanations = cell(1, numel(componentNames));

    for j = 1:numel(componentNames)

        component = componentNames{j};

        outletTerm = ['F_' outletName '*x_' ...
            component '_' outletName];

        componentFeedTerms = cell(1, numel(feedNames));

        for i = 1:numel(feedNames)

            feed = feedNames{i};

            componentFeedTerms{i} = ['F_' feed '*x_' ...
                component '_' feed];

        end

        componentEquations{j} = [outletTerm ' = ' ...
            strjoin(componentFeedTerms, ' + ')];

        explanations{j} = ['Component ' component ...
            ': outlet component flow equals the sum of ' ...
            'component flows in all feeds.'];

    end

    % Collect output
    results.totalEquation = totalEquation;
    results.componentEquations = componentEquations;
    results.explanations = explanations;

    results.variables = [feedTerms, ...
        {['F_' outletName]}];

    results.equationCount = 1 + numel(componentNames);

end
