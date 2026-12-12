-- Shijima (静寂) — OKLCH 等輝度設計による 4 バリアントのカラーパレット定義
-- (deep: 墨 / moss: 苔 / mist: 鈍色霧 / day: 生成り和紙)
local M = {}

M.palettes = {
  deep = {
    is_light   = false,
    bg         = '#151513', -- 墨 (Sumi): 深夜・暗室向け低ハレーション
    bg_dim     = '#10100E',
    bg_hl      = '#20201D',
    bg_sel     = '#2D2E29',
    border     = '#3D3E38',
    fg         = '#C7C4BA', -- 眩しさを抑えた生成り (APCA ~-70)
    fg_dim     = '#8D8D86',
    line_nr    = '#50514B',
    comment    = '#7F7F77',
    moss       = '#8DB28D', -- 若苔: 文字列・追加 (L≈0.725)
    teal       = '#7DB2AF', -- 浅葱: 型・定数     (L≈0.725)
    amber      = '#C1A071', -- 黄土: 関数定義・警告 (L≈0.725)
    coral      = '#D09688', -- 柿渋: キーワード・削除 (L≈0.725)
    error      = '#E57B72', -- 朱:   エラー (彩度差で分離)
    sage       = '#AAB7A7', -- 柳鼠: フィールド・プロパティ (控えめ補助色)
    sand       = '#C19F81', -- 亜麻: 数値         (L≈0.725)
    lavender   = '#A5A2C2', -- 藤鼠: 組み込み定数 (L≈0.725)
    diff_add   = '#1E2A1F',
    diff_chg   = '#28261D',
    diff_del   = '#311E1D',
    diff_txt   = '#2F3A30',
  },
  moss = {
    is_light   = false,
    bg         = '#1B231D', -- 苔 (Moss): 標準ダーク・深い苔緑
    bg_dim     = '#151C17',
    bg_hl      = '#262F29',
    bg_sel     = '#313F35',
    border     = '#415146',
    fg         = '#D2CFC4', -- 生成り (APCA ~-75)
    fg_dim     = '#919992',
    line_nr    = '#536157',
    comment    = '#808B82',
    moss       = '#92B892', -- 若苔 (L≈0.745)
    teal       = '#83B8B5', -- 浅葱 (L≈0.745)
    amber      = '#C9A674', -- 黄土 (L≈0.745)
    coral      = '#D99B8C', -- 柿渋 (L≈0.745)
    error      = '#EC7F76', -- 朱
    sage       = '#AFBEAB', -- 柳鼠
    sand       = '#C9A486', -- 亜麻 (L≈0.745)
    lavender   = '#ABA8C9', -- 藤鼠 (L≈0.745)
    diff_add   = '#233527',
    diff_chg   = '#2D3023',
    diff_del   = '#392423',
    diff_txt   = '#35483A',
  },
  mist = {
    is_light   = false,
    bg         = '#2D2D2A', -- 鈍色霧 (Mist): 明るい部屋向けソフトダーク
    bg_dim     = '#252522',
    bg_hl      = '#383935',
    bg_sel     = '#454741',
    border     = '#575952',
    fg         = '#DAD7CF', -- 霧白 (APCA ~-78)
    fg_dim     = '#A2A29B',
    line_nr    = '#6A6B64',
    comment    = '#94948C',
    moss       = '#9FC59F', -- 若苔 (L≈0.785)
    teal       = '#91C4C2', -- 浅葱 (L≈0.785)
    amber      = '#D5B383', -- 黄土 (L≈0.785)
    coral      = '#E4A89A', -- 柿渋 (L≈0.785)
    error      = '#F48980', -- 朱
    sage       = '#BBC9B8', -- 柳鼠
    sand       = '#D5B193', -- 亜麻 (L≈0.785)
    lavender   = '#B8B5D5', -- 藤鼠 (L≈0.785)
    diff_add   = '#314032',
    diff_chg   = '#3C3A2E',
    diff_del   = '#473130',
    diff_txt   = '#435144',
  },
  day = {
    is_light   = true,
    bg         = '#DDD5C4', -- 古紙和紙 (Dusk Paper): 低発光・低ハレーションの落ち着いたライト
    bg_dim     = '#D6CDBA',
    bg_hl      = '#D1C7B4',
    bg_sel     = '#C2CEBD',
    border     = '#B4AA96',
    fg         = '#35312B', -- 柔らかい墨ブラウン (APCA ~+75)
    fg_dim     = '#59544A',
    line_nr    = '#847D70',
    comment    = '#656055',
    moss       = '#2C6030', -- 深苔     (L≈0.440)
    teal       = '#005F60', -- 鉄浅葱   (L≈0.440)
    amber      = '#724800', -- 焦茶琥珀 (L≈0.440)
    coral      = '#863624', -- 弁柄柿渋 (L≈0.440)
    error      = '#86111B', -- 朱赤
    sage       = '#3C513C', -- 渋柳
    sand       = '#77441A', -- 檜皮     (L≈0.440)
    lavender   = '#544782', -- 江戸紫鼠 (L≈0.440)
    diff_add   = '#C8D6C1',
    diff_chg   = '#D9CBAE',
    diff_del   = '#DBC1B8',
    diff_txt   = '#B4C8AC',
  },
}

return M
