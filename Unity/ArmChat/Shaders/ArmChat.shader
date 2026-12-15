Shader "NyrexFur/ArmChat"
{
    Properties
    {
        [NoScaleOffset] _FontTex ("Font", 2D) = "black" {}
        _BgColor ("Background", Color) = (0.055, 0.055, 0.07, 0.86)
        _TextColor ("Text", Color) = (0.93, 0.93, 0.95, 1)
        _TwitchColor ("Twitch", Color) = (0.66, 0.44, 1, 1)
        _TikTokColor ("TikTok", Color) = (1, 0.17, 0.33, 1)
        _SystemColor ("System", Color) = (0.6, 0.6, 0.65, 1)
        _EventColor ("Events", Color) = (1, 0.78, 0.3, 1)
        _Aspect ("Aspect (width / height)", Float) = 1.7
        _Padding ("Padding", Range(0, 0.25)) = 0.06
        _Corner ("Corner", Range(0, 0.5)) = 0.08
        _LineSpacing ("Line Spacing", Range(1, 2)) = 1.25
        _Brightness ("Brightness", Range(0.2, 2)) = 1
        [HideInInspector] _Char0 ("Char 0", Float) = 0
        [HideInInspector] _Char1 ("Char 1", Float) = 0
        [HideInInspector] _Char2 ("Char 2", Float) = 0
        [HideInInspector] _Char3 ("Char 3", Float) = 0
        [HideInInspector] _Char4 ("Char 4", Float) = 0
        [HideInInspector] _Char5 ("Char 5", Float) = 0
        [HideInInspector] _Char6 ("Char 6", Float) = 0
        [HideInInspector] _Char7 ("Char 7", Float) = 0
        [HideInInspector] _Char8 ("Char 8", Float) = 0
        [HideInInspector] _Char9 ("Char 9", Float) = 0
        [HideInInspector] _Char10 ("Char 10", Float) = 0
        [HideInInspector] _Char11 ("Char 11", Float) = 0
        [HideInInspector] _Char12 ("Char 12", Float) = 0
        [HideInInspector] _Char13 ("Char 13", Float) = 0
        [HideInInspector] _Char14 ("Char 14", Float) = 0
        [HideInInspector] _Char15 ("Char 15", Float) = 0
        [HideInInspector] _Char16 ("Char 16", Float) = 0
        [HideInInspector] _Char17 ("Char 17", Float) = 0
        [HideInInspector] _Char18 ("Char 18", Float) = 0
        [HideInInspector] _Char19 ("Char 19", Float) = 0
        [HideInInspector] _Char20 ("Char 20", Float) = 0
        [HideInInspector] _Char21 ("Char 21", Float) = 0
        [HideInInspector] _Char22 ("Char 22", Float) = 0
        [HideInInspector] _Char23 ("Char 23", Float) = 0
        [HideInInspector] _Char24 ("Char 24", Float) = 0
        [HideInInspector] _Char25 ("Char 25", Float) = 0
        [HideInInspector] _Char26 ("Char 26", Float) = 0
        [HideInInspector] _Char27 ("Char 27", Float) = 0
        [HideInInspector] _Char28 ("Char 28", Float) = 0
        [HideInInspector] _Char29 ("Char 29", Float) = 0
        [HideInInspector] _Char30 ("Char 30", Float) = 0
        [HideInInspector] _Char31 ("Char 31", Float) = 0
        [HideInInspector] _Char32 ("Char 32", Float) = 0
        [HideInInspector] _Char33 ("Char 33", Float) = 0
        [HideInInspector] _Char34 ("Char 34", Float) = 0
        [HideInInspector] _Char35 ("Char 35", Float) = 0
        [HideInInspector] _Char36 ("Char 36", Float) = 0
        [HideInInspector] _Char37 ("Char 37", Float) = 0
        [HideInInspector] _Char38 ("Char 38", Float) = 0
        [HideInInspector] _Char39 ("Char 39", Float) = 0
        [HideInInspector] _Char40 ("Char 40", Float) = 0
        [HideInInspector] _Char41 ("Char 41", Float) = 0
        [HideInInspector] _Char42 ("Char 42", Float) = 0
        [HideInInspector] _Char43 ("Char 43", Float) = 0
        [HideInInspector] _Char44 ("Char 44", Float) = 0
        [HideInInspector] _Char45 ("Char 45", Float) = 0
        [HideInInspector] _Char46 ("Char 46", Float) = 0
        [HideInInspector] _Char47 ("Char 47", Float) = 0
        [HideInInspector] _Char48 ("Char 48", Float) = 0
        [HideInInspector] _Char49 ("Char 49", Float) = 0
        [HideInInspector] _Char50 ("Char 50", Float) = 0
        [HideInInspector] _Char51 ("Char 51", Float) = 0
        [HideInInspector] _Char52 ("Char 52", Float) = 0
        [HideInInspector] _Char53 ("Char 53", Float) = 0
        [HideInInspector] _Char54 ("Char 54", Float) = 0
        [HideInInspector] _Char55 ("Char 55", Float) = 0
        [HideInInspector] _Char56 ("Char 56", Float) = 0
        [HideInInspector] _Char57 ("Char 57", Float) = 0
        [HideInInspector] _Char58 ("Char 58", Float) = 0
        [HideInInspector] _Char59 ("Char 59", Float) = 0
        [HideInInspector] _Char60 ("Char 60", Float) = 0
        [HideInInspector] _Char61 ("Char 61", Float) = 0
        [HideInInspector] _Char62 ("Char 62", Float) = 0
        [HideInInspector] _Char63 ("Char 63", Float) = 0
        [HideInInspector] _Char64 ("Char 64", Float) = 0
        [HideInInspector] _Char65 ("Char 65", Float) = 0
        [HideInInspector] _Char66 ("Char 66", Float) = 0
        [HideInInspector] _Char67 ("Char 67", Float) = 0
        [HideInInspector] _Char68 ("Char 68", Float) = 0
        [HideInInspector] _Char69 ("Char 69", Float) = 0
        [HideInInspector] _Char70 ("Char 70", Float) = 0
        [HideInInspector] _Char71 ("Char 71", Float) = 0
        [HideInInspector] _Char72 ("Char 72", Float) = 0
        [HideInInspector] _Char73 ("Char 73", Float) = 0
        [HideInInspector] _Char74 ("Char 74", Float) = 0
        [HideInInspector] _Char75 ("Char 75", Float) = 0
        [HideInInspector] _Char76 ("Char 76", Float) = 0
        [HideInInspector] _Char77 ("Char 77", Float) = 0
        [HideInInspector] _Char78 ("Char 78", Float) = 0
        [HideInInspector] _Char79 ("Char 79", Float) = 0
        [HideInInspector] _Char80 ("Char 80", Float) = 0
        [HideInInspector] _Char81 ("Char 81", Float) = 0
        [HideInInspector] _Char82 ("Char 82", Float) = 0
        [HideInInspector] _Char83 ("Char 83", Float) = 0
        [HideInInspector] _Char84 ("Char 84", Float) = 0
        [HideInInspector] _Char85 ("Char 85", Float) = 0
        [HideInInspector] _Char86 ("Char 86", Float) = 0
        [HideInInspector] _Char87 ("Char 87", Float) = 0
        [HideInInspector] _Char88 ("Char 88", Float) = 0
        [HideInInspector] _Char89 ("Char 89", Float) = 0
        [HideInInspector] _Char90 ("Char 90", Float) = 0
        [HideInInspector] _Char91 ("Char 91", Float) = 0
        [HideInInspector] _Char92 ("Char 92", Float) = 0
        [HideInInspector] _Char93 ("Char 93", Float) = 0
        [HideInInspector] _Char94 ("Char 94", Float) = 0
        [HideInInspector] _Char95 ("Char 95", Float) = 0
        [HideInInspector] _Char96 ("Char 96", Float) = 0
        [HideInInspector] _Char97 ("Char 97", Float) = 0
        [HideInInspector] _Char98 ("Char 98", Float) = 0
        [HideInInspector] _Char99 ("Char 99", Float) = 0
        [HideInInspector] _Char100 ("Char 100", Float) = 0
        [HideInInspector] _Char101 ("Char 101", Float) = 0
        [HideInInspector] _Char102 ("Char 102", Float) = 0
        [HideInInspector] _Char103 ("Char 103", Float) = 0
        [HideInInspector] _Char104 ("Char 104", Float) = 0
        [HideInInspector] _Char105 ("Char 105", Float) = 0
        [HideInInspector] _Char106 ("Char 106", Float) = 0
        [HideInInspector] _Char107 ("Char 107", Float) = 0
        [HideInInspector] _Char108 ("Char 108", Float) = 0
        [HideInInspector] _Char109 ("Char 109", Float) = 0
        [HideInInspector] _Char110 ("Char 110", Float) = 0
        [HideInInspector] _Char111 ("Char 111", Float) = 0
        [HideInInspector] _Char112 ("Char 112", Float) = 0
        [HideInInspector] _Char113 ("Char 113", Float) = 0
        [HideInInspector] _Char114 ("Char 114", Float) = 0
        [HideInInspector] _Char115 ("Char 115", Float) = 0
        [HideInInspector] _Char116 ("Char 116", Float) = 0
        [HideInInspector] _Char117 ("Char 117", Float) = 0
        [HideInInspector] _Char118 ("Char 118", Float) = 0
        [HideInInspector] _Char119 ("Char 119", Float) = 0
        [HideInInspector] _Char120 ("Char 120", Float) = 0
        [HideInInspector] _Char121 ("Char 121", Float) = 0
        [HideInInspector] _Char122 ("Char 122", Float) = 0
        [HideInInspector] _Char123 ("Char 123", Float) = 0
        [HideInInspector] _Char124 ("Char 124", Float) = 0
        [HideInInspector] _Char125 ("Char 125", Float) = 0
        [HideInInspector] _Char126 ("Char 126", Float) = 0
        [HideInInspector] _Char127 ("Char 127", Float) = 0
        [HideInInspector] _Char128 ("Char 128", Float) = 0
        [HideInInspector] _Char129 ("Char 129", Float) = 0
        [HideInInspector] _Char130 ("Char 130", Float) = 0
        [HideInInspector] _Char131 ("Char 131", Float) = 0
        [HideInInspector] _Char132 ("Char 132", Float) = 0
        [HideInInspector] _Char133 ("Char 133", Float) = 0
        [HideInInspector] _Char134 ("Char 134", Float) = 0
        [HideInInspector] _Char135 ("Char 135", Float) = 0
        [HideInInspector] _Char136 ("Char 136", Float) = 0
        [HideInInspector] _Char137 ("Char 137", Float) = 0
        [HideInInspector] _Char138 ("Char 138", Float) = 0
        [HideInInspector] _Char139 ("Char 139", Float) = 0
        [HideInInspector] _Char140 ("Char 140", Float) = 0
        [HideInInspector] _Char141 ("Char 141", Float) = 0
        [HideInInspector] _Char142 ("Char 142", Float) = 0
        [HideInInspector] _Char143 ("Char 143", Float) = 0
        [HideInInspector] _Char144 ("Char 144", Float) = 0
        [HideInInspector] _Char145 ("Char 145", Float) = 0
        [HideInInspector] _Char146 ("Char 146", Float) = 0
        [HideInInspector] _Char147 ("Char 147", Float) = 0
        [HideInInspector] _Char148 ("Char 148", Float) = 0
        [HideInInspector] _Char149 ("Char 149", Float) = 0
        [HideInInspector] _Char150 ("Char 150", Float) = 0
        [HideInInspector] _Char151 ("Char 151", Float) = 0
        [HideInInspector] _Char152 ("Char 152", Float) = 0
        [HideInInspector] _Char153 ("Char 153", Float) = 0
        [HideInInspector] _Char154 ("Char 154", Float) = 0
        [HideInInspector] _Char155 ("Char 155", Float) = 0
        [HideInInspector] _Char156 ("Char 156", Float) = 0
        [HideInInspector] _Char157 ("Char 157", Float) = 0
        [HideInInspector] _Char158 ("Char 158", Float) = 0
        [HideInInspector] _Char159 ("Char 159", Float) = 0
        [HideInInspector] _Char160 ("Char 160", Float) = 0
        [HideInInspector] _Char161 ("Char 161", Float) = 0
        [HideInInspector] _Char162 ("Char 162", Float) = 0
        [HideInInspector] _Char163 ("Char 163", Float) = 0
        [HideInInspector] _Char164 ("Char 164", Float) = 0
        [HideInInspector] _Char165 ("Char 165", Float) = 0
        [HideInInspector] _Char166 ("Char 166", Float) = 0
        [HideInInspector] _Char167 ("Char 167", Float) = 0
        [HideInInspector] _Char168 ("Char 168", Float) = 0
        [HideInInspector] _Char169 ("Char 169", Float) = 0
        [HideInInspector] _Char170 ("Char 170", Float) = 0
        [HideInInspector] _Char171 ("Char 171", Float) = 0
        [HideInInspector] _Char172 ("Char 172", Float) = 0
        [HideInInspector] _Char173 ("Char 173", Float) = 0
        [HideInInspector] _Char174 ("Char 174", Float) = 0
        [HideInInspector] _Char175 ("Char 175", Float) = 0
        [HideInInspector] _Char176 ("Char 176", Float) = 0
        [HideInInspector] _Char177 ("Char 177", Float) = 0
        [HideInInspector] _Char178 ("Char 178", Float) = 0
        [HideInInspector] _Char179 ("Char 179", Float) = 0
        [HideInInspector] _Char180 ("Char 180", Float) = 0
        [HideInInspector] _Char181 ("Char 181", Float) = 0
        [HideInInspector] _Char182 ("Char 182", Float) = 0
        [HideInInspector] _Char183 ("Char 183", Float) = 0
        [HideInInspector] _Char184 ("Char 184", Float) = 0
        [HideInInspector] _Char185 ("Char 185", Float) = 0
        [HideInInspector] _Char186 ("Char 186", Float) = 0
        [HideInInspector] _Char187 ("Char 187", Float) = 0
        [HideInInspector] _Char188 ("Char 188", Float) = 0
        [HideInInspector] _Char189 ("Char 189", Float) = 0
        [HideInInspector] _Char190 ("Char 190", Float) = 0
        [HideInInspector] _Char191 ("Char 191", Float) = 0
        [HideInInspector] _Char192 ("Char 192", Float) = 0
        [HideInInspector] _Char193 ("Char 193", Float) = 0
        [HideInInspector] _Char194 ("Char 194", Float) = 0
        [HideInInspector] _Char195 ("Char 195", Float) = 0
        [HideInInspector] _Char196 ("Char 196", Float) = 0
        [HideInInspector] _Char197 ("Char 197", Float) = 0
        [HideInInspector] _Char198 ("Char 198", Float) = 0
        [HideInInspector] _Char199 ("Char 199", Float) = 0
        [HideInInspector] _Char200 ("Char 200", Float) = 0
        [HideInInspector] _Char201 ("Char 201", Float) = 0
        [HideInInspector] _Char202 ("Char 202", Float) = 0
        [HideInInspector] _Char203 ("Char 203", Float) = 0
        [HideInInspector] _Char204 ("Char 204", Float) = 0
        [HideInInspector] _Char205 ("Char 205", Float) = 0
        [HideInInspector] _Char206 ("Char 206", Float) = 0
        [HideInInspector] _Char207 ("Char 207", Float) = 0
        [HideInInspector] _Char208 ("Char 208", Float) = 0
        [HideInInspector] _Char209 ("Char 209", Float) = 0
        [HideInInspector] _Char210 ("Char 210", Float) = 0
        [HideInInspector] _Char211 ("Char 211", Float) = 0
        [HideInInspector] _Char212 ("Char 212", Float) = 0
        [HideInInspector] _Char213 ("Char 213", Float) = 0
        [HideInInspector] _Char214 ("Char 214", Float) = 0
        [HideInInspector] _Char215 ("Char 215", Float) = 0
        [HideInInspector] _Char216 ("Char 216", Float) = 0
        [HideInInspector] _Char217 ("Char 217", Float) = 0
        [HideInInspector] _Char218 ("Char 218", Float) = 0
        [HideInInspector] _Char219 ("Char 219", Float) = 0
        [HideInInspector] _Char220 ("Char 220", Float) = 0
        [HideInInspector] _Char221 ("Char 221", Float) = 0
        [HideInInspector] _Char222 ("Char 222", Float) = 0
        [HideInInspector] _Char223 ("Char 223", Float) = 0
        [HideInInspector] _Char224 ("Char 224", Float) = 0
        [HideInInspector] _Char225 ("Char 225", Float) = 0
        [HideInInspector] _Char226 ("Char 226", Float) = 0
        [HideInInspector] _Char227 ("Char 227", Float) = 0
        [HideInInspector] _Char228 ("Char 228", Float) = 0
        [HideInInspector] _Char229 ("Char 229", Float) = 0
        [HideInInspector] _Char230 ("Char 230", Float) = 0
        [HideInInspector] _Char231 ("Char 231", Float) = 0
        [HideInInspector] _Char232 ("Char 232", Float) = 0
        [HideInInspector] _Char233 ("Char 233", Float) = 0
        [HideInInspector] _Char234 ("Char 234", Float) = 0
        [HideInInspector] _Char235 ("Char 235", Float) = 0
        [HideInInspector] _Char236 ("Char 236", Float) = 0
        [HideInInspector] _Char237 ("Char 237", Float) = 0
        [HideInInspector] _Char238 ("Char 238", Float) = 0
        [HideInInspector] _Char239 ("Char 239", Float) = 0
        [HideInInspector] _Char240 ("Char 240", Float) = 0
        [HideInInspector] _Char241 ("Char 241", Float) = 0
        [HideInInspector] _Char242 ("Char 242", Float) = 0
        [HideInInspector] _Char243 ("Char 243", Float) = 0
        [HideInInspector] _Char244 ("Char 244", Float) = 0
        [HideInInspector] _Char245 ("Char 245", Float) = 0
        [HideInInspector] _Char246 ("Char 246", Float) = 0
        [HideInInspector] _Char247 ("Char 247", Float) = 0
        [HideInInspector] _Char248 ("Char 248", Float) = 0
        [HideInInspector] _Char249 ("Char 249", Float) = 0
        [HideInInspector] _Char250 ("Char 250", Float) = 0
        [HideInInspector] _Char251 ("Char 251", Float) = 0
        [HideInInspector] _Char252 ("Char 252", Float) = 0
        [HideInInspector] _Char253 ("Char 253", Float) = 0
        [HideInInspector] _Char254 ("Char 254", Float) = 0
        [HideInInspector] _Char255 ("Char 255", Float) = 0
        [HideInInspector] _Char256 ("Char 256", Float) = 0
        [HideInInspector] _Char257 ("Char 257", Float) = 0
        [HideInInspector] _Char258 ("Char 258", Float) = 0
        [HideInInspector] _Char259 ("Char 259", Float) = 0
        [HideInInspector] _Char260 ("Char 260", Float) = 0
        [HideInInspector] _Char261 ("Char 261", Float) = 0
        [HideInInspector] _Char262 ("Char 262", Float) = 0
        [HideInInspector] _Char263 ("Char 263", Float) = 0
        [HideInInspector] _Char264 ("Char 264", Float) = 0
        [HideInInspector] _Char265 ("Char 265", Float) = 0
        [HideInInspector] _Char266 ("Char 266", Float) = 0
        [HideInInspector] _Char267 ("Char 267", Float) = 0
        [HideInInspector] _Char268 ("Char 268", Float) = 0
        [HideInInspector] _Char269 ("Char 269", Float) = 0
        [HideInInspector] _Char270 ("Char 270", Float) = 0
        [HideInInspector] _Char271 ("Char 271", Float) = 0
        [HideInInspector] _Char272 ("Char 272", Float) = 0
        [HideInInspector] _Char273 ("Char 273", Float) = 0
        [HideInInspector] _Char274 ("Char 274", Float) = 0
        [HideInInspector] _Char275 ("Char 275", Float) = 0
        [HideInInspector] _Char276 ("Char 276", Float) = 0
        [HideInInspector] _Char277 ("Char 277", Float) = 0
        [HideInInspector] _Char278 ("Char 278", Float) = 0
        [HideInInspector] _Char279 ("Char 279", Float) = 0
        [HideInInspector] _Char280 ("Char 280", Float) = 0
        [HideInInspector] _Char281 ("Char 281", Float) = 0
        [HideInInspector] _Char282 ("Char 282", Float) = 0
        [HideInInspector] _Char283 ("Char 283", Float) = 0
        [HideInInspector] _Char284 ("Char 284", Float) = 0
        [HideInInspector] _Char285 ("Char 285", Float) = 0
        [HideInInspector] _Char286 ("Char 286", Float) = 0
        [HideInInspector] _Char287 ("Char 287", Float) = 0
        [HideInInspector] _Char288 ("Char 288", Float) = 0
        [HideInInspector] _Char289 ("Char 289", Float) = 0
        [HideInInspector] _Char290 ("Char 290", Float) = 0
        [HideInInspector] _Char291 ("Char 291", Float) = 0
        [HideInInspector] _Char292 ("Char 292", Float) = 0
        [HideInInspector] _Char293 ("Char 293", Float) = 0
        [HideInInspector] _Char294 ("Char 294", Float) = 0
        [HideInInspector] _Char295 ("Char 295", Float) = 0
        [HideInInspector] _Char296 ("Char 296", Float) = 0
        [HideInInspector] _Char297 ("Char 297", Float) = 0
        [HideInInspector] _Char298 ("Char 298", Float) = 0
        [HideInInspector] _Char299 ("Char 299", Float) = 0
        [HideInInspector] _Char300 ("Char 300", Float) = 0
        [HideInInspector] _Char301 ("Char 301", Float) = 0
        [HideInInspector] _Char302 ("Char 302", Float) = 0
        [HideInInspector] _Char303 ("Char 303", Float) = 0
        [HideInInspector] _Char304 ("Char 304", Float) = 0
        [HideInInspector] _Char305 ("Char 305", Float) = 0
        [HideInInspector] _Char306 ("Char 306", Float) = 0
        [HideInInspector] _Char307 ("Char 307", Float) = 0
        [HideInInspector] _Char308 ("Char 308", Float) = 0
        [HideInInspector] _Char309 ("Char 309", Float) = 0
        [HideInInspector] _Char310 ("Char 310", Float) = 0
        [HideInInspector] _Char311 ("Char 311", Float) = 0
        [HideInInspector] _Char312 ("Char 312", Float) = 0
        [HideInInspector] _Char313 ("Char 313", Float) = 0
        [HideInInspector] _Char314 ("Char 314", Float) = 0
        [HideInInspector] _Char315 ("Char 315", Float) = 0
        [HideInInspector] _Char316 ("Char 316", Float) = 0
        [HideInInspector] _Char317 ("Char 317", Float) = 0
        [HideInInspector] _Char318 ("Char 318", Float) = 0
        [HideInInspector] _Char319 ("Char 319", Float) = 0
        [HideInInspector] _Char320 ("Char 320", Float) = 0
        [HideInInspector] _Char321 ("Char 321", Float) = 0
        [HideInInspector] _Char322 ("Char 322", Float) = 0
        [HideInInspector] _Char323 ("Char 323", Float) = 0
        [HideInInspector] _Char324 ("Char 324", Float) = 0
        [HideInInspector] _Char325 ("Char 325", Float) = 0
        [HideInInspector] _Char326 ("Char 326", Float) = 0
        [HideInInspector] _Char327 ("Char 327", Float) = 0
        [HideInInspector] _Char328 ("Char 328", Float) = 0
        [HideInInspector] _Char329 ("Char 329", Float) = 0
        [HideInInspector] _Char330 ("Char 330", Float) = 0
        [HideInInspector] _Char331 ("Char 331", Float) = 0
        [HideInInspector] _Char332 ("Char 332", Float) = 0
        [HideInInspector] _Char333 ("Char 333", Float) = 0
        [HideInInspector] _Char334 ("Char 334", Float) = 0
        [HideInInspector] _Char335 ("Char 335", Float) = 0
        [HideInInspector] _Char336 ("Char 336", Float) = 0
        [HideInInspector] _Char337 ("Char 337", Float) = 0
        [HideInInspector] _Char338 ("Char 338", Float) = 0
        [HideInInspector] _Char339 ("Char 339", Float) = 0
        [HideInInspector] _Char340 ("Char 340", Float) = 0
        [HideInInspector] _Char341 ("Char 341", Float) = 0
        [HideInInspector] _Char342 ("Char 342", Float) = 0
        [HideInInspector] _Char343 ("Char 343", Float) = 0
        [HideInInspector] _Char344 ("Char 344", Float) = 0
        [HideInInspector] _Char345 ("Char 345", Float) = 0
        [HideInInspector] _Char346 ("Char 346", Float) = 0
        [HideInInspector] _Char347 ("Char 347", Float) = 0
        [HideInInspector] _Char348 ("Char 348", Float) = 0
        [HideInInspector] _Char349 ("Char 349", Float) = 0
        [HideInInspector] _Char350 ("Char 350", Float) = 0
        [HideInInspector] _Char351 ("Char 351", Float) = 0
        [HideInInspector] _Char352 ("Char 352", Float) = 0
        [HideInInspector] _Char353 ("Char 353", Float) = 0
        [HideInInspector] _Char354 ("Char 354", Float) = 0
        [HideInInspector] _Char355 ("Char 355", Float) = 0
        [HideInInspector] _Char356 ("Char 356", Float) = 0
        [HideInInspector] _Char357 ("Char 357", Float) = 0
        [HideInInspector] _Char358 ("Char 358", Float) = 0
        [HideInInspector] _Char359 ("Char 359", Float) = 0
        [HideInInspector] _Char360 ("Char 360", Float) = 0
        [HideInInspector] _Char361 ("Char 361", Float) = 0
        [HideInInspector] _Char362 ("Char 362", Float) = 0
        [HideInInspector] _Char363 ("Char 363", Float) = 0
        [HideInInspector] _Char364 ("Char 364", Float) = 0
        [HideInInspector] _Char365 ("Char 365", Float) = 0
        [HideInInspector] _Char366 ("Char 366", Float) = 0
        [HideInInspector] _Char367 ("Char 367", Float) = 0
        [HideInInspector] _Char368 ("Char 368", Float) = 0
        [HideInInspector] _Char369 ("Char 369", Float) = 0
        [HideInInspector] _Char370 ("Char 370", Float) = 0
        [HideInInspector] _Char371 ("Char 371", Float) = 0
        [HideInInspector] _Char372 ("Char 372", Float) = 0
        [HideInInspector] _Char373 ("Char 373", Float) = 0
        [HideInInspector] _Char374 ("Char 374", Float) = 0
        [HideInInspector] _Char375 ("Char 375", Float) = 0
        [HideInInspector] _Char376 ("Char 376", Float) = 0
        [HideInInspector] _Char377 ("Char 377", Float) = 0
        [HideInInspector] _Char378 ("Char 378", Float) = 0
        [HideInInspector] _Char379 ("Char 379", Float) = 0
        [HideInInspector] _Char380 ("Char 380", Float) = 0
        [HideInInspector] _Char381 ("Char 381", Float) = 0
        [HideInInspector] _Char382 ("Char 382", Float) = 0
        [HideInInspector] _Char383 ("Char 383", Float) = 0
        [HideInInspector] _Char384 ("Char 384", Float) = 0
        [HideInInspector] _Char385 ("Char 385", Float) = 0
        [HideInInspector] _Char386 ("Char 386", Float) = 0
        [HideInInspector] _Char387 ("Char 387", Float) = 0
        [HideInInspector] _Char388 ("Char 388", Float) = 0
        [HideInInspector] _Char389 ("Char 389", Float) = 0
        [HideInInspector] _Char390 ("Char 390", Float) = 0
        [HideInInspector] _Char391 ("Char 391", Float) = 0
        [HideInInspector] _Char392 ("Char 392", Float) = 0
        [HideInInspector] _Char393 ("Char 393", Float) = 0
        [HideInInspector] _Char394 ("Char 394", Float) = 0
        [HideInInspector] _Char395 ("Char 395", Float) = 0
        [HideInInspector] _Char396 ("Char 396", Float) = 0
        [HideInInspector] _Char397 ("Char 397", Float) = 0
        [HideInInspector] _Char398 ("Char 398", Float) = 0
        [HideInInspector] _Char399 ("Char 399", Float) = 0
    }

    SubShader
    {
        Tags
        {
            "Queue" = "Transparent"
            "RenderType" = "Transparent"
            "IgnoreProjector" = "True"
            "PreviewType" = "Plane"
            "DisableBatching" = "True"
            "VRCFallback" = "Hidden"
        }

        Blend SrcAlpha OneMinusSrcAlpha
        ZWrite Off
        Cull Off

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 4.0
            #pragma only_renderers d3d11
            #include "UnityCG.cginc"

            sampler2D _FontTex;
            float4 _BgColor;
            float4 _TextColor;
            float4 _TwitchColor;
            float4 _TikTokColor;
            float4 _SystemColor;
            float4 _EventColor;
            float _Aspect;
            float _Padding;
            float _Corner;
            float _LineSpacing;
            float _Brightness;

            CBUFFER_START(ArmChatChars)
                float _Chars[400] : packoffset(c0);
                float _Char0 : packoffset(c0);
                float _Char1 : packoffset(c1);
                float _Char2 : packoffset(c2);
                float _Char3 : packoffset(c3);
                float _Char4 : packoffset(c4);
                float _Char5 : packoffset(c5);
                float _Char6 : packoffset(c6);
                float _Char7 : packoffset(c7);
                float _Char8 : packoffset(c8);
                float _Char9 : packoffset(c9);
                float _Char10 : packoffset(c10);
                float _Char11 : packoffset(c11);
                float _Char12 : packoffset(c12);
                float _Char13 : packoffset(c13);
                float _Char14 : packoffset(c14);
                float _Char15 : packoffset(c15);
                float _Char16 : packoffset(c16);
                float _Char17 : packoffset(c17);
                float _Char18 : packoffset(c18);
                float _Char19 : packoffset(c19);
                float _Char20 : packoffset(c20);
                float _Char21 : packoffset(c21);
                float _Char22 : packoffset(c22);
                float _Char23 : packoffset(c23);
                float _Char24 : packoffset(c24);
                float _Char25 : packoffset(c25);
                float _Char26 : packoffset(c26);
                float _Char27 : packoffset(c27);
                float _Char28 : packoffset(c28);
                float _Char29 : packoffset(c29);
                float _Char30 : packoffset(c30);
                float _Char31 : packoffset(c31);
                float _Char32 : packoffset(c32);
                float _Char33 : packoffset(c33);
                float _Char34 : packoffset(c34);
                float _Char35 : packoffset(c35);
                float _Char36 : packoffset(c36);
                float _Char37 : packoffset(c37);
                float _Char38 : packoffset(c38);
                float _Char39 : packoffset(c39);
                float _Char40 : packoffset(c40);
                float _Char41 : packoffset(c41);
                float _Char42 : packoffset(c42);
                float _Char43 : packoffset(c43);
                float _Char44 : packoffset(c44);
                float _Char45 : packoffset(c45);
                float _Char46 : packoffset(c46);
                float _Char47 : packoffset(c47);
                float _Char48 : packoffset(c48);
                float _Char49 : packoffset(c49);
                float _Char50 : packoffset(c50);
                float _Char51 : packoffset(c51);
                float _Char52 : packoffset(c52);
                float _Char53 : packoffset(c53);
                float _Char54 : packoffset(c54);
                float _Char55 : packoffset(c55);
                float _Char56 : packoffset(c56);
                float _Char57 : packoffset(c57);
                float _Char58 : packoffset(c58);
                float _Char59 : packoffset(c59);
                float _Char60 : packoffset(c60);
                float _Char61 : packoffset(c61);
                float _Char62 : packoffset(c62);
                float _Char63 : packoffset(c63);
                float _Char64 : packoffset(c64);
                float _Char65 : packoffset(c65);
                float _Char66 : packoffset(c66);
                float _Char67 : packoffset(c67);
                float _Char68 : packoffset(c68);
                float _Char69 : packoffset(c69);
                float _Char70 : packoffset(c70);
                float _Char71 : packoffset(c71);
                float _Char72 : packoffset(c72);
                float _Char73 : packoffset(c73);
                float _Char74 : packoffset(c74);
                float _Char75 : packoffset(c75);
                float _Char76 : packoffset(c76);
                float _Char77 : packoffset(c77);
                float _Char78 : packoffset(c78);
                float _Char79 : packoffset(c79);
                float _Char80 : packoffset(c80);
                float _Char81 : packoffset(c81);
                float _Char82 : packoffset(c82);
                float _Char83 : packoffset(c83);
                float _Char84 : packoffset(c84);
                float _Char85 : packoffset(c85);
                float _Char86 : packoffset(c86);
                float _Char87 : packoffset(c87);
                float _Char88 : packoffset(c88);
                float _Char89 : packoffset(c89);
                float _Char90 : packoffset(c90);
                float _Char91 : packoffset(c91);
                float _Char92 : packoffset(c92);
                float _Char93 : packoffset(c93);
                float _Char94 : packoffset(c94);
                float _Char95 : packoffset(c95);
                float _Char96 : packoffset(c96);
                float _Char97 : packoffset(c97);
                float _Char98 : packoffset(c98);
                float _Char99 : packoffset(c99);
                float _Char100 : packoffset(c100);
                float _Char101 : packoffset(c101);
                float _Char102 : packoffset(c102);
                float _Char103 : packoffset(c103);
                float _Char104 : packoffset(c104);
                float _Char105 : packoffset(c105);
                float _Char106 : packoffset(c106);
                float _Char107 : packoffset(c107);
                float _Char108 : packoffset(c108);
                float _Char109 : packoffset(c109);
                float _Char110 : packoffset(c110);
                float _Char111 : packoffset(c111);
                float _Char112 : packoffset(c112);
                float _Char113 : packoffset(c113);
                float _Char114 : packoffset(c114);
                float _Char115 : packoffset(c115);
                float _Char116 : packoffset(c116);
                float _Char117 : packoffset(c117);
                float _Char118 : packoffset(c118);
                float _Char119 : packoffset(c119);
                float _Char120 : packoffset(c120);
                float _Char121 : packoffset(c121);
                float _Char122 : packoffset(c122);
                float _Char123 : packoffset(c123);
                float _Char124 : packoffset(c124);
                float _Char125 : packoffset(c125);
                float _Char126 : packoffset(c126);
                float _Char127 : packoffset(c127);
                float _Char128 : packoffset(c128);
                float _Char129 : packoffset(c129);
                float _Char130 : packoffset(c130);
                float _Char131 : packoffset(c131);
                float _Char132 : packoffset(c132);
                float _Char133 : packoffset(c133);
                float _Char134 : packoffset(c134);
                float _Char135 : packoffset(c135);
                float _Char136 : packoffset(c136);
                float _Char137 : packoffset(c137);
                float _Char138 : packoffset(c138);
                float _Char139 : packoffset(c139);
                float _Char140 : packoffset(c140);
                float _Char141 : packoffset(c141);
                float _Char142 : packoffset(c142);
                float _Char143 : packoffset(c143);
                float _Char144 : packoffset(c144);
                float _Char145 : packoffset(c145);
                float _Char146 : packoffset(c146);
                float _Char147 : packoffset(c147);
                float _Char148 : packoffset(c148);
                float _Char149 : packoffset(c149);
                float _Char150 : packoffset(c150);
                float _Char151 : packoffset(c151);
                float _Char152 : packoffset(c152);
                float _Char153 : packoffset(c153);
                float _Char154 : packoffset(c154);
                float _Char155 : packoffset(c155);
                float _Char156 : packoffset(c156);
                float _Char157 : packoffset(c157);
                float _Char158 : packoffset(c158);
                float _Char159 : packoffset(c159);
                float _Char160 : packoffset(c160);
                float _Char161 : packoffset(c161);
                float _Char162 : packoffset(c162);
                float _Char163 : packoffset(c163);
                float _Char164 : packoffset(c164);
                float _Char165 : packoffset(c165);
                float _Char166 : packoffset(c166);
                float _Char167 : packoffset(c167);
                float _Char168 : packoffset(c168);
                float _Char169 : packoffset(c169);
                float _Char170 : packoffset(c170);
                float _Char171 : packoffset(c171);
                float _Char172 : packoffset(c172);
                float _Char173 : packoffset(c173);
                float _Char174 : packoffset(c174);
                float _Char175 : packoffset(c175);
                float _Char176 : packoffset(c176);
                float _Char177 : packoffset(c177);
                float _Char178 : packoffset(c178);
                float _Char179 : packoffset(c179);
                float _Char180 : packoffset(c180);
                float _Char181 : packoffset(c181);
                float _Char182 : packoffset(c182);
                float _Char183 : packoffset(c183);
                float _Char184 : packoffset(c184);
                float _Char185 : packoffset(c185);
                float _Char186 : packoffset(c186);
                float _Char187 : packoffset(c187);
                float _Char188 : packoffset(c188);
                float _Char189 : packoffset(c189);
                float _Char190 : packoffset(c190);
                float _Char191 : packoffset(c191);
                float _Char192 : packoffset(c192);
                float _Char193 : packoffset(c193);
                float _Char194 : packoffset(c194);
                float _Char195 : packoffset(c195);
                float _Char196 : packoffset(c196);
                float _Char197 : packoffset(c197);
                float _Char198 : packoffset(c198);
                float _Char199 : packoffset(c199);
                float _Char200 : packoffset(c200);
                float _Char201 : packoffset(c201);
                float _Char202 : packoffset(c202);
                float _Char203 : packoffset(c203);
                float _Char204 : packoffset(c204);
                float _Char205 : packoffset(c205);
                float _Char206 : packoffset(c206);
                float _Char207 : packoffset(c207);
                float _Char208 : packoffset(c208);
                float _Char209 : packoffset(c209);
                float _Char210 : packoffset(c210);
                float _Char211 : packoffset(c211);
                float _Char212 : packoffset(c212);
                float _Char213 : packoffset(c213);
                float _Char214 : packoffset(c214);
                float _Char215 : packoffset(c215);
                float _Char216 : packoffset(c216);
                float _Char217 : packoffset(c217);
                float _Char218 : packoffset(c218);
                float _Char219 : packoffset(c219);
                float _Char220 : packoffset(c220);
                float _Char221 : packoffset(c221);
                float _Char222 : packoffset(c222);
                float _Char223 : packoffset(c223);
                float _Char224 : packoffset(c224);
                float _Char225 : packoffset(c225);
                float _Char226 : packoffset(c226);
                float _Char227 : packoffset(c227);
                float _Char228 : packoffset(c228);
                float _Char229 : packoffset(c229);
                float _Char230 : packoffset(c230);
                float _Char231 : packoffset(c231);
                float _Char232 : packoffset(c232);
                float _Char233 : packoffset(c233);
                float _Char234 : packoffset(c234);
                float _Char235 : packoffset(c235);
                float _Char236 : packoffset(c236);
                float _Char237 : packoffset(c237);
                float _Char238 : packoffset(c238);
                float _Char239 : packoffset(c239);
                float _Char240 : packoffset(c240);
                float _Char241 : packoffset(c241);
                float _Char242 : packoffset(c242);
                float _Char243 : packoffset(c243);
                float _Char244 : packoffset(c244);
                float _Char245 : packoffset(c245);
                float _Char246 : packoffset(c246);
                float _Char247 : packoffset(c247);
                float _Char248 : packoffset(c248);
                float _Char249 : packoffset(c249);
                float _Char250 : packoffset(c250);
                float _Char251 : packoffset(c251);
                float _Char252 : packoffset(c252);
                float _Char253 : packoffset(c253);
                float _Char254 : packoffset(c254);
                float _Char255 : packoffset(c255);
                float _Char256 : packoffset(c256);
                float _Char257 : packoffset(c257);
                float _Char258 : packoffset(c258);
                float _Char259 : packoffset(c259);
                float _Char260 : packoffset(c260);
                float _Char261 : packoffset(c261);
                float _Char262 : packoffset(c262);
                float _Char263 : packoffset(c263);
                float _Char264 : packoffset(c264);
                float _Char265 : packoffset(c265);
                float _Char266 : packoffset(c266);
                float _Char267 : packoffset(c267);
                float _Char268 : packoffset(c268);
                float _Char269 : packoffset(c269);
                float _Char270 : packoffset(c270);
                float _Char271 : packoffset(c271);
                float _Char272 : packoffset(c272);
                float _Char273 : packoffset(c273);
                float _Char274 : packoffset(c274);
                float _Char275 : packoffset(c275);
                float _Char276 : packoffset(c276);
                float _Char277 : packoffset(c277);
                float _Char278 : packoffset(c278);
                float _Char279 : packoffset(c279);
                float _Char280 : packoffset(c280);
                float _Char281 : packoffset(c281);
                float _Char282 : packoffset(c282);
                float _Char283 : packoffset(c283);
                float _Char284 : packoffset(c284);
                float _Char285 : packoffset(c285);
                float _Char286 : packoffset(c286);
                float _Char287 : packoffset(c287);
                float _Char288 : packoffset(c288);
                float _Char289 : packoffset(c289);
                float _Char290 : packoffset(c290);
                float _Char291 : packoffset(c291);
                float _Char292 : packoffset(c292);
                float _Char293 : packoffset(c293);
                float _Char294 : packoffset(c294);
                float _Char295 : packoffset(c295);
                float _Char296 : packoffset(c296);
                float _Char297 : packoffset(c297);
                float _Char298 : packoffset(c298);
                float _Char299 : packoffset(c299);
                float _Char300 : packoffset(c300);
                float _Char301 : packoffset(c301);
                float _Char302 : packoffset(c302);
                float _Char303 : packoffset(c303);
                float _Char304 : packoffset(c304);
                float _Char305 : packoffset(c305);
                float _Char306 : packoffset(c306);
                float _Char307 : packoffset(c307);
                float _Char308 : packoffset(c308);
                float _Char309 : packoffset(c309);
                float _Char310 : packoffset(c310);
                float _Char311 : packoffset(c311);
                float _Char312 : packoffset(c312);
                float _Char313 : packoffset(c313);
                float _Char314 : packoffset(c314);
                float _Char315 : packoffset(c315);
                float _Char316 : packoffset(c316);
                float _Char317 : packoffset(c317);
                float _Char318 : packoffset(c318);
                float _Char319 : packoffset(c319);
                float _Char320 : packoffset(c320);
                float _Char321 : packoffset(c321);
                float _Char322 : packoffset(c322);
                float _Char323 : packoffset(c323);
                float _Char324 : packoffset(c324);
                float _Char325 : packoffset(c325);
                float _Char326 : packoffset(c326);
                float _Char327 : packoffset(c327);
                float _Char328 : packoffset(c328);
                float _Char329 : packoffset(c329);
                float _Char330 : packoffset(c330);
                float _Char331 : packoffset(c331);
                float _Char332 : packoffset(c332);
                float _Char333 : packoffset(c333);
                float _Char334 : packoffset(c334);
                float _Char335 : packoffset(c335);
                float _Char336 : packoffset(c336);
                float _Char337 : packoffset(c337);
                float _Char338 : packoffset(c338);
                float _Char339 : packoffset(c339);
                float _Char340 : packoffset(c340);
                float _Char341 : packoffset(c341);
                float _Char342 : packoffset(c342);
                float _Char343 : packoffset(c343);
                float _Char344 : packoffset(c344);
                float _Char345 : packoffset(c345);
                float _Char346 : packoffset(c346);
                float _Char347 : packoffset(c347);
                float _Char348 : packoffset(c348);
                float _Char349 : packoffset(c349);
                float _Char350 : packoffset(c350);
                float _Char351 : packoffset(c351);
                float _Char352 : packoffset(c352);
                float _Char353 : packoffset(c353);
                float _Char354 : packoffset(c354);
                float _Char355 : packoffset(c355);
                float _Char356 : packoffset(c356);
                float _Char357 : packoffset(c357);
                float _Char358 : packoffset(c358);
                float _Char359 : packoffset(c359);
                float _Char360 : packoffset(c360);
                float _Char361 : packoffset(c361);
                float _Char362 : packoffset(c362);
                float _Char363 : packoffset(c363);
                float _Char364 : packoffset(c364);
                float _Char365 : packoffset(c365);
                float _Char366 : packoffset(c366);
                float _Char367 : packoffset(c367);
                float _Char368 : packoffset(c368);
                float _Char369 : packoffset(c369);
                float _Char370 : packoffset(c370);
                float _Char371 : packoffset(c371);
                float _Char372 : packoffset(c372);
                float _Char373 : packoffset(c373);
                float _Char374 : packoffset(c374);
                float _Char375 : packoffset(c375);
                float _Char376 : packoffset(c376);
                float _Char377 : packoffset(c377);
                float _Char378 : packoffset(c378);
                float _Char379 : packoffset(c379);
                float _Char380 : packoffset(c380);
                float _Char381 : packoffset(c381);
                float _Char382 : packoffset(c382);
                float _Char383 : packoffset(c383);
                float _Char384 : packoffset(c384);
                float _Char385 : packoffset(c385);
                float _Char386 : packoffset(c386);
                float _Char387 : packoffset(c387);
                float _Char388 : packoffset(c388);
                float _Char389 : packoffset(c389);
                float _Char390 : packoffset(c390);
                float _Char391 : packoffset(c391);
                float _Char392 : packoffset(c392);
                float _Char393 : packoffset(c393);
                float _Char394 : packoffset(c394);
                float _Char395 : packoffset(c395);
                float _Char396 : packoffset(c396);
                float _Char397 : packoffset(c397);
                float _Char398 : packoffset(c398);
                float _Char399 : packoffset(c399);
            CBUFFER_END

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct v2f
            {
                float4 pos : SV_POSITION;
                float2 uv : TEXCOORD0;
                UNITY_VERTEX_OUTPUT_STEREO
            };

            v2f vert(appdata v)
            {
                v2f o;
                UNITY_SETUP_INSTANCE_ID(v);
                UNITY_INITIALIZE_OUTPUT(v2f, o);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
                o.pos = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv;
                return o;
            }

            int decode(float v)
            {
                int c = (int)round(v);
                return c < 0 ? c + 255 : c;
            }

            float3 rowColor(int marker)
            {
                if ((marker & 8) != 0) return _EventColor.rgb;
                marker = marker & 3;
                if (marker == 1) return _TwitchColor.rgb;
                if (marker == 2) return _TikTokColor.rgb;
                if (marker == 3) return _SystemColor.rgb;
                return _TextColor.rgb;
            }

            float4 frag(v2f i, fixed facing : VFACE) : SV_Target
            {
                float2 uv = i.uv;
                if (facing < 0) uv.x = 1.0 - uv.x;

                float2 halfSize = float2(_Aspect, 1.0) * 0.5;
                float2 q = (uv - 0.5) * float2(_Aspect, 1.0);
                float radius = min(_Corner, 0.5) * 0.5;
                float2 d = abs(q) - (halfSize - radius);
                float sd = length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - radius;
                float aa = max(fwidth(sd), 1e-5);
                float shape = 1.0 - smoothstep(-aa, aa, sd);

                float areaH = 1.0 - 2.0 * _Padding;
                float areaW = min(areaH * 2.0 / _LineSpacing, _Aspect - 2.0 * _Padding);
                float2 areaMin = float2(-areaW * 0.5, -areaH * 0.5);
                float2 p = (q - areaMin) / float2(areaW, areaH);

                float2 cellF = float2(p.x, 1.0 - p.y) * float2(40.0, 10.0);
                float2 k = float2(1.0 / 16.0, -_LineSpacing / 8.0);
                float2 gradX = ddx(cellF) * k;
                float2 gradY = ddy(cellF) * k;
                float2 w = fwidth(cellF);

                float textA = 0.0;
                float3 textC = _TextColor.rgb;

                if (p.x >= 0.0 && p.x < 1.0 && p.y >= 0.0 && p.y < 1.0)
                {
                    int col = min((int)floor(cellF.x), 39);
                    int row = min((int)floor(cellF.y), 9);
                    float2 cuv = frac(cellF);

                    int marker = decode(_Chars[row * 40]);
                    float3 accent = rowColor(marker);

                    if (col == 0)
                    {
                        if ((marker & 3) != 0)
                        {
                            int nextMarker = row < 9 ? decode(_Chars[(row + 1) * 40]) : 0;
                            float top = (marker & 4) != 0 ? -1.0 : 0.12;
                            float bottom = (nextMarker & 4) != 0 ? 2.0 : 0.88;
                            float bx = smoothstep(0.22 - w.x, 0.22 + w.x, cuv.x) * (1.0 - smoothstep(0.52 - w.x, 0.52 + w.x, cuv.x));
                            float by = smoothstep(top - w.y, top + w.y, cuv.y) * (1.0 - smoothstep(bottom - w.y, bottom + w.y, cuv.y));
                            textA = bx * by;
                            textC = accent;
                        }
                    }
                    else
                    {
                        int code = decode(_Chars[row * 40 + col]);
                        bool isAccent = code >= 128;
                        int g = isAccent ? code - 128 : code;
                        if (g > 3 && g != 32 && g < 127)
                        {
                            float gy = (cuv.y - 0.5) * _LineSpacing + 0.5;
                            if (gy >= 0.0 && gy <= 1.0)
                            {
                                float2 a = float2(((g % 16) + cuv.x) / 16.0, 1.0 - ((g / 16) + gy) / 8.0);
                                float4 t = tex2Dgrad(_FontTex, a, gradX, gradY);
                                textA = t.a;
                                textC = isAccent ? accent : _TextColor.rgb;
                            }
                        }
                    }
                }

                float4 c = _BgColor;
                c.rgb = lerp(c.rgb, textC * _Brightness, textA);
                c.a = lerp(c.a, 1.0, textA) * shape;
                return c;
            }
            ENDCG
        }
    }
}
