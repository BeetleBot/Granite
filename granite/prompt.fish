function fish_prompt
    set -l result $status
    set -l branch (command git symbolic-ref --short -q HEAD 2>/dev/null)
    set_color eceef2
    printf '%s' (prompt_pwd)
    if test -n "$branch"
        set_color a6abb8
        printf '  %s' "$branch"
    end
    set_color 6e7482
    if test $result -ne 0
        set_color e6a3a9
    end
    printf '  ❯ '
    set_color normal
end
