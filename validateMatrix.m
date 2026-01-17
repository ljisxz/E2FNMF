
function validateMatrix(M)
    if ~isnumeric(M) || ~ismatrix(M)
        error('所有元素必须是数值型二维矩阵。');
    end
end
