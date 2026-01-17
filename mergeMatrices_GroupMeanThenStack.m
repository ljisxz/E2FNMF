function R = mergeMatrices_GroupMeanThenStack(mats)
% mergeMatrices_GroupMeanThenStack
% 按“行数”对若干矩阵分组；每组内逐元素平均；最后按该组在输入中首次出现的顺序纵向拼接。
%
% 用法：
%   R = mergeMatrices_GroupMeanThenStack({A, B, C, ...});
%
% 约束：
%   - 输入为非空元胞数组，元素均为数值型二维矩阵；
%   - 所有矩阵的列数必须一致。

    narginchk(1,1);
    assert(iscell(mats) && ~isempty(mats), '输入必须是非空元胞数组（如 {A,B,C,...}）。');

    % 基本校验 & 列数一致性检查
    validateMatrix(mats{1});
    nCol = size(mats{1}, 2);
    for k = 1:numel(mats)
        validateMatrix(mats{k});
        if size(mats{k}, 2) ~= nCol
            error('第 %d 个矩阵的列数(%d)与第 1 个矩阵的列数(%d)不一致。', ...
                  k, size(mats{k},2), nCol);
        end
    end

    % 依“行数”分组（保持首次出现的顺序）
    rowCounts = cellfun(@(M) size(M,1), mats);
    [uniqRows, ~, grpIdx] = unique(rowCounts, 'stable');  % 'stable' 保证出现顺序

    % 逐组求平均并堆叠
    R = [];
    for g = 1:numel(uniqRows)
        members = find(grpIdx == g);
        % 将同组矩阵在第三维拼起来，再对第三维求均值
        stack3=0;
        L=length(members);
        for i=1:L
          stack3=stack3+mats{members(i)};
        end
        stack3=stack3/L;
       % stack3 = cat(3, mats{members});
       % Gmean  = mean(stack3, 3);
        % 纵向拼接
        R = [R; stack3]; %#ok<AGROW>
    end
end
