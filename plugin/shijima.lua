-- :Shijima [deep|moss|mist|day] で起動直後から手軽に切り替えられるコマンドを登録する
if vim.fn.exists(':Shijima') == 0 then
  vim.api.nvim_create_user_command('Shijima', function(opts)
    require('shijima').load(opts.args ~= '' and opts.args or nil)
  end, {
    nargs = '?',
    complete = function()
      return { 'deep', 'moss', 'mist', 'day' }
    end,
    desc = 'Shijima カラースキームのバリアントを切り替える',
  })
end
