function [idx_labeled,idx_unlabeled,uvals, y_mapped]=sel(Y,per)
     N=length(Y);
    [uvals, ~, y_mapped] = unique(Y, 'stable');   % y_mapped ∈ {1..C}
    class_num = numel(uvals);

    % ----------------- 分层抽样：已标注/未标注索引 -----------------
    idx_labeled = [];
    for c = 1:class_num
        idx_c = find(y_mapped == c);
        nc = numel(idx_c);
        lc = max(1, floor(per * nc));  % 至少取 1 个，避免某类全未标注（如不需要可改回 floor）
        if lc > 0
            pick = idx_c(randperm(nc, lc));
            idx_labeled = [idx_labeled; pick(:)];
        end
    end
    idx_labeled = sort(idx_labeled, 'ascend');
    mask = true(N,1); mask(idx_labeled) = false;
    idx_unlabeled = find(mask);

end