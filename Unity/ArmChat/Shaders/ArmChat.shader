Shader "!_Nyrex/Avatar/ArmChat"
{
    Properties
    {
        [NoScaleOffset] _FontTex ("Font", 2D) = "black" {}
        [NoScaleOffset] _IconTex ("Icons", 2D) = "black" {}
        _BgColor ("Background", Color) = (0.055, 0.055, 0.07, 0.86)
        _TextColor ("Text", Color) = (0.93, 0.93, 0.95, 1)
        _TwitchColor ("Twitch", Color) = (0.66, 0.44, 1, 1)
        _TikTokColor ("TikTok", Color) = (1, 0.17, 0.33, 1)
        _SystemColor ("System", Color) = (0.6, 0.6, 0.65, 1)
        _EventColor ("Events", Color) = (1, 0.78, 0.3, 1)
        _Padding ("Padding", Range(0, 0.25)) = 0.015
        _Corner ("Corner", Range(0, 0.5)) = 0.03
        _LineSpacing ("Line Spacing", Range(1, 2)) = 1.25
        _Brightness ("Brightness", Range(0.2, 2)) = 1
        [HideInInspector] _P0 ("Packed 0", Float) = 0
        [HideInInspector] _P1 ("Packed 1", Float) = 0
        [HideInInspector] _P2 ("Packed 2", Float) = 0
        [HideInInspector] _P3 ("Packed 3", Float) = 0
        [HideInInspector] _P4 ("Packed 4", Float) = 0
        [HideInInspector] _P5 ("Packed 5", Float) = 0
        [HideInInspector] _P6 ("Packed 6", Float) = 0
        [HideInInspector] _P7 ("Packed 7", Float) = 0
        [HideInInspector] _P8 ("Packed 8", Float) = 0
        [HideInInspector] _P9 ("Packed 9", Float) = 0
        [HideInInspector] _P10 ("Packed 10", Float) = 0
        [HideInInspector] _P11 ("Packed 11", Float) = 0
        [HideInInspector] _P12 ("Packed 12", Float) = 0
        [HideInInspector] _P13 ("Packed 13", Float) = 0
        [HideInInspector] _P14 ("Packed 14", Float) = 0
        [HideInInspector] _P15 ("Packed 15", Float) = 0
        [HideInInspector] _P16 ("Packed 16", Float) = 0
        [HideInInspector] _P17 ("Packed 17", Float) = 0
        [HideInInspector] _P18 ("Packed 18", Float) = 0
        [HideInInspector] _P19 ("Packed 19", Float) = 0
        [HideInInspector] _P20 ("Packed 20", Float) = 0
        [HideInInspector] _P21 ("Packed 21", Float) = 0
        [HideInInspector] _P22 ("Packed 22", Float) = 0
        [HideInInspector] _P23 ("Packed 23", Float) = 0
        [HideInInspector] _P24 ("Packed 24", Float) = 0
        [HideInInspector] _P25 ("Packed 25", Float) = 0
        [HideInInspector] _P26 ("Packed 26", Float) = 0
        [HideInInspector] _P27 ("Packed 27", Float) = 0
        [HideInInspector] _P28 ("Packed 28", Float) = 0
        [HideInInspector] _P29 ("Packed 29", Float) = 0
        [HideInInspector] _P30 ("Packed 30", Float) = 0
        [HideInInspector] _P31 ("Packed 31", Float) = 0
        [HideInInspector] _P32 ("Packed 32", Float) = 0
        [HideInInspector] _P33 ("Packed 33", Float) = 0
        [HideInInspector] _P34 ("Packed 34", Float) = 0
        [HideInInspector] _P35 ("Packed 35", Float) = 0
        [HideInInspector] _P36 ("Packed 36", Float) = 0
        [HideInInspector] _P37 ("Packed 37", Float) = 0
        [HideInInspector] _P38 ("Packed 38", Float) = 0
        [HideInInspector] _P39 ("Packed 39", Float) = 0
        [HideInInspector] _P40 ("Packed 40", Float) = 0
        [HideInInspector] _P41 ("Packed 41", Float) = 0
        [HideInInspector] _P42 ("Packed 42", Float) = 0
        [HideInInspector] _P43 ("Packed 43", Float) = 0
        [HideInInspector] _P44 ("Packed 44", Float) = 0
        [HideInInspector] _P45 ("Packed 45", Float) = 0
        [HideInInspector] _P46 ("Packed 46", Float) = 0
        [HideInInspector] _P47 ("Packed 47", Float) = 0
        [HideInInspector] _P48 ("Packed 48", Float) = 0
        [HideInInspector] _P49 ("Packed 49", Float) = 0
        [HideInInspector] _P50 ("Packed 50", Float) = 0
        [HideInInspector] _P51 ("Packed 51", Float) = 0
        [HideInInspector] _P52 ("Packed 52", Float) = 0
        [HideInInspector] _P53 ("Packed 53", Float) = 0
        [HideInInspector] _P54 ("Packed 54", Float) = 0
        [HideInInspector] _P55 ("Packed 55", Float) = 0
        [HideInInspector] _P56 ("Packed 56", Float) = 0
        [HideInInspector] _P57 ("Packed 57", Float) = 0
        [HideInInspector] _P58 ("Packed 58", Float) = 0
        [HideInInspector] _P59 ("Packed 59", Float) = 0
        [HideInInspector] _P60 ("Packed 60", Float) = 0
        [HideInInspector] _P61 ("Packed 61", Float) = 0
        [HideInInspector] _P62 ("Packed 62", Float) = 0
        [HideInInspector] _P63 ("Packed 63", Float) = 0
        [HideInInspector] _P64 ("Packed 64", Float) = 0
        [HideInInspector] _P65 ("Packed 65", Float) = 0
        [HideInInspector] _P66 ("Packed 66", Float) = 0
        [HideInInspector] _P67 ("Packed 67", Float) = 0
        [HideInInspector] _P68 ("Packed 68", Float) = 0
        [HideInInspector] _P69 ("Packed 69", Float) = 0
        [HideInInspector] _P70 ("Packed 70", Float) = 0
        [HideInInspector] _P71 ("Packed 71", Float) = 0
        [HideInInspector] _P72 ("Packed 72", Float) = 0
        [HideInInspector] _P73 ("Packed 73", Float) = 0
        [HideInInspector] _P74 ("Packed 74", Float) = 0
        [HideInInspector] _P75 ("Packed 75", Float) = 0
        [HideInInspector] _P76 ("Packed 76", Float) = 0
        [HideInInspector] _P77 ("Packed 77", Float) = 0
        [HideInInspector] _P78 ("Packed 78", Float) = 0
        [HideInInspector] _P79 ("Packed 79", Float) = 0
        [HideInInspector] _P80 ("Packed 80", Float) = 0
        [HideInInspector] _P81 ("Packed 81", Float) = 0
        [HideInInspector] _P82 ("Packed 82", Float) = 0
        [HideInInspector] _P83 ("Packed 83", Float) = 0
        [HideInInspector] _P84 ("Packed 84", Float) = 0
        [HideInInspector] _P85 ("Packed 85", Float) = 0
        [HideInInspector] _P86 ("Packed 86", Float) = 0
        [HideInInspector] _P87 ("Packed 87", Float) = 0
        [HideInInspector] _P88 ("Packed 88", Float) = 0
        [HideInInspector] _P89 ("Packed 89", Float) = 0
        [HideInInspector] _P90 ("Packed 90", Float) = 0
        [HideInInspector] _P91 ("Packed 91", Float) = 0
        [HideInInspector] _P92 ("Packed 92", Float) = 0
        [HideInInspector] _P93 ("Packed 93", Float) = 0
        [HideInInspector] _P94 ("Packed 94", Float) = 0
        [HideInInspector] _P95 ("Packed 95", Float) = 0
        [HideInInspector] _P96 ("Packed 96", Float) = 0
        [HideInInspector] _P97 ("Packed 97", Float) = 0
        [HideInInspector] _P98 ("Packed 98", Float) = 0
        [HideInInspector] _P99 ("Packed 99", Float) = 0
        [HideInInspector] _P100 ("Packed 100", Float) = 0
        [HideInInspector] _P101 ("Packed 101", Float) = 0
        [HideInInspector] _P102 ("Packed 102", Float) = 0
        [HideInInspector] _P103 ("Packed 103", Float) = 0
        [HideInInspector] _P104 ("Packed 104", Float) = 0
        [HideInInspector] _P105 ("Packed 105", Float) = 0
        [HideInInspector] _P106 ("Packed 106", Float) = 0
        [HideInInspector] _P107 ("Packed 107", Float) = 0
        [HideInInspector] _P108 ("Packed 108", Float) = 0
        [HideInInspector] _P109 ("Packed 109", Float) = 0
        [HideInInspector] _P110 ("Packed 110", Float) = 0
        [HideInInspector] _P111 ("Packed 111", Float) = 0
        [HideInInspector] _P112 ("Packed 112", Float) = 0
        [HideInInspector] _P113 ("Packed 113", Float) = 0
        [HideInInspector] _P114 ("Packed 114", Float) = 0
        [HideInInspector] _P115 ("Packed 115", Float) = 0
        [HideInInspector] _P116 ("Packed 116", Float) = 0
        [HideInInspector] _P117 ("Packed 117", Float) = 0
        [HideInInspector] _P118 ("Packed 118", Float) = 0
        [HideInInspector] _P119 ("Packed 119", Float) = 0
        [HideInInspector] _P120 ("Packed 120", Float) = 0
        [HideInInspector] _P121 ("Packed 121", Float) = 0
        [HideInInspector] _P122 ("Packed 122", Float) = 0
        [HideInInspector] _P123 ("Packed 123", Float) = 0
        [HideInInspector] _P124 ("Packed 124", Float) = 0
        [HideInInspector] _P125 ("Packed 125", Float) = 0
        [HideInInspector] _P126 ("Packed 126", Float) = 0
        [HideInInspector] _P127 ("Packed 127", Float) = 0
        [HideInInspector] _P128 ("Packed 128", Float) = 0
        [HideInInspector] _P129 ("Packed 129", Float) = 0
        [HideInInspector] _P130 ("Packed 130", Float) = 0
        [HideInInspector] _P131 ("Packed 131", Float) = 0
        [HideInInspector] _P132 ("Packed 132", Float) = 0
        [HideInInspector] _P133 ("Packed 133", Float) = 0
        [HideInInspector] _P134 ("Packed 134", Float) = 0
        [HideInInspector] _P135 ("Packed 135", Float) = 0
        [HideInInspector] _P136 ("Packed 136", Float) = 0
        [HideInInspector] _P137 ("Packed 137", Float) = 0
        [HideInInspector] _P138 ("Packed 138", Float) = 0
        [HideInInspector] _P139 ("Packed 139", Float) = 0
        [HideInInspector] _P140 ("Packed 140", Float) = 0
        [HideInInspector] _P141 ("Packed 141", Float) = 0
        [HideInInspector] _P142 ("Packed 142", Float) = 0
        [HideInInspector] _P143 ("Packed 143", Float) = 0
        [HideInInspector] _P144 ("Packed 144", Float) = 0
        [HideInInspector] _P145 ("Packed 145", Float) = 0
        [HideInInspector] _P146 ("Packed 146", Float) = 0
        [HideInInspector] _P147 ("Packed 147", Float) = 0
        [HideInInspector] _P148 ("Packed 148", Float) = 0
        [HideInInspector] _P149 ("Packed 149", Float) = 0
        [HideInInspector] _P150 ("Packed 150", Float) = 0
        [HideInInspector] _P151 ("Packed 151", Float) = 0
        [HideInInspector] _P152 ("Packed 152", Float) = 0
        [HideInInspector] _P153 ("Packed 153", Float) = 0
        [HideInInspector] _P154 ("Packed 154", Float) = 0
        [HideInInspector] _P155 ("Packed 155", Float) = 0
        [HideInInspector] _P156 ("Packed 156", Float) = 0
        [HideInInspector] _P157 ("Packed 157", Float) = 0
        [HideInInspector] _P158 ("Packed 158", Float) = 0
        [HideInInspector] _P159 ("Packed 159", Float) = 0
        [HideInInspector] _P160 ("Packed 160", Float) = 0
        [HideInInspector] _P161 ("Packed 161", Float) = 0
        [HideInInspector] _P162 ("Packed 162", Float) = 0
        [HideInInspector] _P163 ("Packed 163", Float) = 0
        [HideInInspector] _P164 ("Packed 164", Float) = 0
        [HideInInspector] _P165 ("Packed 165", Float) = 0
        [HideInInspector] _P166 ("Packed 166", Float) = 0
        [HideInInspector] _P167 ("Packed 167", Float) = 0
        [HideInInspector] _P168 ("Packed 168", Float) = 0
        [HideInInspector] _P169 ("Packed 169", Float) = 0
        [HideInInspector] _P170 ("Packed 170", Float) = 0
        [HideInInspector] _P171 ("Packed 171", Float) = 0
        [HideInInspector] _P172 ("Packed 172", Float) = 0
        [HideInInspector] _P173 ("Packed 173", Float) = 0
        [HideInInspector] _P174 ("Packed 174", Float) = 0
        [HideInInspector] _P175 ("Packed 175", Float) = 0
        [HideInInspector] _P176 ("Packed 176", Float) = 0
        [HideInInspector] _P177 ("Packed 177", Float) = 0
        [HideInInspector] _P178 ("Packed 178", Float) = 0
        [HideInInspector] _P179 ("Packed 179", Float) = 0
        [HideInInspector] _P180 ("Packed 180", Float) = 0
        [HideInInspector] _P181 ("Packed 181", Float) = 0
        [HideInInspector] _P182 ("Packed 182", Float) = 0
        [HideInInspector] _P183 ("Packed 183", Float) = 0
        [HideInInspector] _P184 ("Packed 184", Float) = 0
        [HideInInspector] _P185 ("Packed 185", Float) = 0
        [HideInInspector] _P186 ("Packed 186", Float) = 0
        [HideInInspector] _P187 ("Packed 187", Float) = 0
        [HideInInspector] _P188 ("Packed 188", Float) = 0
        [HideInInspector] _P189 ("Packed 189", Float) = 0
        [HideInInspector] _P190 ("Packed 190", Float) = 0
        [HideInInspector] _P191 ("Packed 191", Float) = 0
        [HideInInspector] _P192 ("Packed 192", Float) = 0
        [HideInInspector] _P193 ("Packed 193", Float) = 0
        [HideInInspector] _P194 ("Packed 194", Float) = 0
        [HideInInspector] _P195 ("Packed 195", Float) = 0
        [HideInInspector] _P196 ("Packed 196", Float) = 0
        [HideInInspector] _P197 ("Packed 197", Float) = 0
        [HideInInspector] _P198 ("Packed 198", Float) = 0
        [HideInInspector] _P199 ("Packed 199", Float) = 0
        [HideInInspector] _P200 ("Packed 200", Float) = 0
        [HideInInspector] _P201 ("Packed 201", Float) = 0
        [HideInInspector] _P202 ("Packed 202", Float) = 0
        [HideInInspector] _P203 ("Packed 203", Float) = 0
        [HideInInspector] _P204 ("Packed 204", Float) = 0
        [HideInInspector] _P205 ("Packed 205", Float) = 0
        [HideInInspector] _P206 ("Packed 206", Float) = 0
        [HideInInspector] _P207 ("Packed 207", Float) = 0
        [HideInInspector] _P208 ("Packed 208", Float) = 0
        [HideInInspector] _P209 ("Packed 209", Float) = 0
        [HideInInspector] _P210 ("Packed 210", Float) = 0
        [HideInInspector] _P211 ("Packed 211", Float) = 0
        [HideInInspector] _P212 ("Packed 212", Float) = 0
        [HideInInspector] _P213 ("Packed 213", Float) = 0
        [HideInInspector] _P214 ("Packed 214", Float) = 0
        [HideInInspector] _P215 ("Packed 215", Float) = 0
        [HideInInspector] _P216 ("Packed 216", Float) = 0
        [HideInInspector] _P217 ("Packed 217", Float) = 0
        [HideInInspector] _P218 ("Packed 218", Float) = 0
        [HideInInspector] _P219 ("Packed 219", Float) = 0
        [HideInInspector] _P220 ("Packed 220", Float) = 0
        [HideInInspector] _P221 ("Packed 221", Float) = 0
        [HideInInspector] _P222 ("Packed 222", Float) = 0
        [HideInInspector] _P223 ("Packed 223", Float) = 0
        [HideInInspector] _P224 ("Packed 224", Float) = 0
        [HideInInspector] _P225 ("Packed 225", Float) = 0
        [HideInInspector] _P226 ("Packed 226", Float) = 0
        [HideInInspector] _P227 ("Packed 227", Float) = 0
        [HideInInspector] _P228 ("Packed 228", Float) = 0
        [HideInInspector] _P229 ("Packed 229", Float) = 0
        [HideInInspector] _P230 ("Packed 230", Float) = 0
        [HideInInspector] _P231 ("Packed 231", Float) = 0
        [HideInInspector] _P232 ("Packed 232", Float) = 0
        [HideInInspector] _P233 ("Packed 233", Float) = 0
        [HideInInspector] _P234 ("Packed 234", Float) = 0
        [HideInInspector] _P235 ("Packed 235", Float) = 0
        [HideInInspector] _P236 ("Packed 236", Float) = 0
        [HideInInspector] _P237 ("Packed 237", Float) = 0
        [HideInInspector] _P238 ("Packed 238", Float) = 0
        [HideInInspector] _P239 ("Packed 239", Float) = 0
        [HideInInspector] _P240 ("Packed 240", Float) = 0
        [HideInInspector] _P241 ("Packed 241", Float) = 0
        [HideInInspector] _P242 ("Packed 242", Float) = 0
        [HideInInspector] _P243 ("Packed 243", Float) = 0
        [HideInInspector] _P244 ("Packed 244", Float) = 0
        [HideInInspector] _P245 ("Packed 245", Float) = 0
        [HideInInspector] _P246 ("Packed 246", Float) = 0
        [HideInInspector] _P247 ("Packed 247", Float) = 0
        [HideInInspector] _P248 ("Packed 248", Float) = 0
        [HideInInspector] _P249 ("Packed 249", Float) = 0
        [HideInInspector] _P250 ("Packed 250", Float) = 0
        [HideInInspector] _P251 ("Packed 251", Float) = 0
        [HideInInspector] _P252 ("Packed 252", Float) = 0
        [HideInInspector] _P253 ("Packed 253", Float) = 0
        [HideInInspector] _P254 ("Packed 254", Float) = 0
        [HideInInspector] _P255 ("Packed 255", Float) = 0
        [HideInInspector] _P256 ("Packed 256", Float) = 0
        [HideInInspector] _P257 ("Packed 257", Float) = 0
        [HideInInspector] _P258 ("Packed 258", Float) = 0
        [HideInInspector] _P259 ("Packed 259", Float) = 0
        [HideInInspector] _P260 ("Packed 260", Float) = 0
        [HideInInspector] _P261 ("Packed 261", Float) = 0
        [HideInInspector] _P262 ("Packed 262", Float) = 0
        [HideInInspector] _P263 ("Packed 263", Float) = 0
        [HideInInspector] _P264 ("Packed 264", Float) = 0
        [HideInInspector] _P265 ("Packed 265", Float) = 0
        [HideInInspector] _P266 ("Packed 266", Float) = 0
        [HideInInspector] _P267 ("Packed 267", Float) = 0
        [HideInInspector] _P268 ("Packed 268", Float) = 0
        [HideInInspector] _P269 ("Packed 269", Float) = 0
        [HideInInspector] _P270 ("Packed 270", Float) = 0
        [HideInInspector] _P271 ("Packed 271", Float) = 0
        [HideInInspector] _P272 ("Packed 272", Float) = 0
        [HideInInspector] _P273 ("Packed 273", Float) = 0
        [HideInInspector] _P274 ("Packed 274", Float) = 0
        [HideInInspector] _P275 ("Packed 275", Float) = 0
        [HideInInspector] _P276 ("Packed 276", Float) = 0
        [HideInInspector] _P277 ("Packed 277", Float) = 0
        [HideInInspector] _P278 ("Packed 278", Float) = 0
        [HideInInspector] _P279 ("Packed 279", Float) = 0
        [HideInInspector] _P280 ("Packed 280", Float) = 0
        [HideInInspector] _P281 ("Packed 281", Float) = 0
        [HideInInspector] _P282 ("Packed 282", Float) = 0
        [HideInInspector] _P283 ("Packed 283", Float) = 0
        [HideInInspector] _P284 ("Packed 284", Float) = 0
        [HideInInspector] _P285 ("Packed 285", Float) = 0
        [HideInInspector] _P286 ("Packed 286", Float) = 0
        [HideInInspector] _P287 ("Packed 287", Float) = 0
        [HideInInspector] _P288 ("Packed 288", Float) = 0
        [HideInInspector] _P289 ("Packed 289", Float) = 0
        [HideInInspector] _P290 ("Packed 290", Float) = 0
        [HideInInspector] _P291 ("Packed 291", Float) = 0
        [HideInInspector] _P292 ("Packed 292", Float) = 0
        [HideInInspector] _P293 ("Packed 293", Float) = 0
        [HideInInspector] _P294 ("Packed 294", Float) = 0
        [HideInInspector] _P295 ("Packed 295", Float) = 0
        [HideInInspector] _P296 ("Packed 296", Float) = 0
        [HideInInspector] _P297 ("Packed 297", Float) = 0
        [HideInInspector] _P298 ("Packed 298", Float) = 0
        [HideInInspector] _P299 ("Packed 299", Float) = 0
        [HideInInspector] _P300 ("Packed 300", Float) = 0
        [HideInInspector] _P301 ("Packed 301", Float) = 0
        [HideInInspector] _P302 ("Packed 302", Float) = 0
        [HideInInspector] _P303 ("Packed 303", Float) = 0
        [HideInInspector] _P304 ("Packed 304", Float) = 0
        [HideInInspector] _P305 ("Packed 305", Float) = 0
        [HideInInspector] _P306 ("Packed 306", Float) = 0
        [HideInInspector] _P307 ("Packed 307", Float) = 0
        [HideInInspector] _P308 ("Packed 308", Float) = 0
        [HideInInspector] _P309 ("Packed 309", Float) = 0
        [HideInInspector] _P310 ("Packed 310", Float) = 0
        [HideInInspector] _P311 ("Packed 311", Float) = 0
        [HideInInspector] _P312 ("Packed 312", Float) = 0
        [HideInInspector] _P313 ("Packed 313", Float) = 0
        [HideInInspector] _P314 ("Packed 314", Float) = 0
        [HideInInspector] _P315 ("Packed 315", Float) = 0
        [HideInInspector] _P316 ("Packed 316", Float) = 0
        [HideInInspector] _P317 ("Packed 317", Float) = 0
        [HideInInspector] _P318 ("Packed 318", Float) = 0
        [HideInInspector] _P319 ("Packed 319", Float) = 0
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
            sampler2D _IconTex;
            float4 _BgColor;
            float4 _TextColor;
            float4 _TwitchColor;
            float4 _TikTokColor;
            float4 _SystemColor;
            float4 _EventColor;
            float _Padding;
            float _Corner;
            float _LineSpacing;
            float _Brightness;

            float _P0;
            float _P1;
            float _P2;
            float _P3;
            float _P4;
            float _P5;
            float _P6;
            float _P7;
            float _P8;
            float _P9;
            float _P10;
            float _P11;
            float _P12;
            float _P13;
            float _P14;
            float _P15;
            float _P16;
            float _P17;
            float _P18;
            float _P19;
            float _P20;
            float _P21;
            float _P22;
            float _P23;
            float _P24;
            float _P25;
            float _P26;
            float _P27;
            float _P28;
            float _P29;
            float _P30;
            float _P31;
            float _P32;
            float _P33;
            float _P34;
            float _P35;
            float _P36;
            float _P37;
            float _P38;
            float _P39;
            float _P40;
            float _P41;
            float _P42;
            float _P43;
            float _P44;
            float _P45;
            float _P46;
            float _P47;
            float _P48;
            float _P49;
            float _P50;
            float _P51;
            float _P52;
            float _P53;
            float _P54;
            float _P55;
            float _P56;
            float _P57;
            float _P58;
            float _P59;
            float _P60;
            float _P61;
            float _P62;
            float _P63;
            float _P64;
            float _P65;
            float _P66;
            float _P67;
            float _P68;
            float _P69;
            float _P70;
            float _P71;
            float _P72;
            float _P73;
            float _P74;
            float _P75;
            float _P76;
            float _P77;
            float _P78;
            float _P79;
            float _P80;
            float _P81;
            float _P82;
            float _P83;
            float _P84;
            float _P85;
            float _P86;
            float _P87;
            float _P88;
            float _P89;
            float _P90;
            float _P91;
            float _P92;
            float _P93;
            float _P94;
            float _P95;
            float _P96;
            float _P97;
            float _P98;
            float _P99;
            float _P100;
            float _P101;
            float _P102;
            float _P103;
            float _P104;
            float _P105;
            float _P106;
            float _P107;
            float _P108;
            float _P109;
            float _P110;
            float _P111;
            float _P112;
            float _P113;
            float _P114;
            float _P115;
            float _P116;
            float _P117;
            float _P118;
            float _P119;
            float _P120;
            float _P121;
            float _P122;
            float _P123;
            float _P124;
            float _P125;
            float _P126;
            float _P127;
            float _P128;
            float _P129;
            float _P130;
            float _P131;
            float _P132;
            float _P133;
            float _P134;
            float _P135;
            float _P136;
            float _P137;
            float _P138;
            float _P139;
            float _P140;
            float _P141;
            float _P142;
            float _P143;
            float _P144;
            float _P145;
            float _P146;
            float _P147;
            float _P148;
            float _P149;
            float _P150;
            float _P151;
            float _P152;
            float _P153;
            float _P154;
            float _P155;
            float _P156;
            float _P157;
            float _P158;
            float _P159;
            float _P160;
            float _P161;
            float _P162;
            float _P163;
            float _P164;
            float _P165;
            float _P166;
            float _P167;
            float _P168;
            float _P169;
            float _P170;
            float _P171;
            float _P172;
            float _P173;
            float _P174;
            float _P175;
            float _P176;
            float _P177;
            float _P178;
            float _P179;
            float _P180;
            float _P181;
            float _P182;
            float _P183;
            float _P184;
            float _P185;
            float _P186;
            float _P187;
            float _P188;
            float _P189;
            float _P190;
            float _P191;
            float _P192;
            float _P193;
            float _P194;
            float _P195;
            float _P196;
            float _P197;
            float _P198;
            float _P199;
            float _P200;
            float _P201;
            float _P202;
            float _P203;
            float _P204;
            float _P205;
            float _P206;
            float _P207;
            float _P208;
            float _P209;
            float _P210;
            float _P211;
            float _P212;
            float _P213;
            float _P214;
            float _P215;
            float _P216;
            float _P217;
            float _P218;
            float _P219;
            float _P220;
            float _P221;
            float _P222;
            float _P223;
            float _P224;
            float _P225;
            float _P226;
            float _P227;
            float _P228;
            float _P229;
            float _P230;
            float _P231;
            float _P232;
            float _P233;
            float _P234;
            float _P235;
            float _P236;
            float _P237;
            float _P238;
            float _P239;
            float _P240;
            float _P241;
            float _P242;
            float _P243;
            float _P244;
            float _P245;
            float _P246;
            float _P247;
            float _P248;
            float _P249;
            float _P250;
            float _P251;
            float _P252;
            float _P253;
            float _P254;
            float _P255;
            float _P256;
            float _P257;
            float _P258;
            float _P259;
            float _P260;
            float _P261;
            float _P262;
            float _P263;
            float _P264;
            float _P265;
            float _P266;
            float _P267;
            float _P268;
            float _P269;
            float _P270;
            float _P271;
            float _P272;
            float _P273;
            float _P274;
            float _P275;
            float _P276;
            float _P277;
            float _P278;
            float _P279;
            float _P280;
            float _P281;
            float _P282;
            float _P283;
            float _P284;
            float _P285;
            float _P286;
            float _P287;
            float _P288;
            float _P289;
            float _P290;
            float _P291;
            float _P292;
            float _P293;
            float _P294;
            float _P295;
            float _P296;
            float _P297;
            float _P298;
            float _P299;
            float _P300;
            float _P301;
            float _P302;
            float _P303;
            float _P304;
            float _P305;
            float _P306;
            float _P307;
            float _P308;
            float _P309;
            float _P310;
            float _P311;
            float _P312;
            float _P313;
            float _P314;
            float _P315;
            float _P316;
            float _P317;
            float _P318;
            float _P319;

            float packedAt(int j)
            {
                if (j < 160)
                {
                    if (j < 80)
                    {
                        if (j < 40)
                        {
                            if (j < 20)
                            {
                                if (j < 10)
                                {
                                    if (j < 5)
                                    {
                                        if (j < 2)
                                        {
                                            if (j < 1)
                                            {
                                                return _P0;
                                            }
                                            else
                                            {
                                                return _P1;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 3)
                                            {
                                                return _P2;
                                            }
                                            else
                                            {
                                                if (j < 4)
                                                {
                                                    return _P3;
                                                }
                                                else
                                                {
                                                    return _P4;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 7)
                                        {
                                            if (j < 6)
                                            {
                                                return _P5;
                                            }
                                            else
                                            {
                                                return _P6;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 8)
                                            {
                                                return _P7;
                                            }
                                            else
                                            {
                                                if (j < 9)
                                                {
                                                    return _P8;
                                                }
                                                else
                                                {
                                                    return _P9;
                                                }
                                            }
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 15)
                                    {
                                        if (j < 12)
                                        {
                                            if (j < 11)
                                            {
                                                return _P10;
                                            }
                                            else
                                            {
                                                return _P11;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 13)
                                            {
                                                return _P12;
                                            }
                                            else
                                            {
                                                if (j < 14)
                                                {
                                                    return _P13;
                                                }
                                                else
                                                {
                                                    return _P14;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 17)
                                        {
                                            if (j < 16)
                                            {
                                                return _P15;
                                            }
                                            else
                                            {
                                                return _P16;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 18)
                                            {
                                                return _P17;
                                            }
                                            else
                                            {
                                                if (j < 19)
                                                {
                                                    return _P18;
                                                }
                                                else
                                                {
                                                    return _P19;
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            else
                            {
                                if (j < 30)
                                {
                                    if (j < 25)
                                    {
                                        if (j < 22)
                                        {
                                            if (j < 21)
                                            {
                                                return _P20;
                                            }
                                            else
                                            {
                                                return _P21;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 23)
                                            {
                                                return _P22;
                                            }
                                            else
                                            {
                                                if (j < 24)
                                                {
                                                    return _P23;
                                                }
                                                else
                                                {
                                                    return _P24;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 27)
                                        {
                                            if (j < 26)
                                            {
                                                return _P25;
                                            }
                                            else
                                            {
                                                return _P26;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 28)
                                            {
                                                return _P27;
                                            }
                                            else
                                            {
                                                if (j < 29)
                                                {
                                                    return _P28;
                                                }
                                                else
                                                {
                                                    return _P29;
                                                }
                                            }
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 35)
                                    {
                                        if (j < 32)
                                        {
                                            if (j < 31)
                                            {
                                                return _P30;
                                            }
                                            else
                                            {
                                                return _P31;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 33)
                                            {
                                                return _P32;
                                            }
                                            else
                                            {
                                                if (j < 34)
                                                {
                                                    return _P33;
                                                }
                                                else
                                                {
                                                    return _P34;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 37)
                                        {
                                            if (j < 36)
                                            {
                                                return _P35;
                                            }
                                            else
                                            {
                                                return _P36;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 38)
                                            {
                                                return _P37;
                                            }
                                            else
                                            {
                                                if (j < 39)
                                                {
                                                    return _P38;
                                                }
                                                else
                                                {
                                                    return _P39;
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        else
                        {
                            if (j < 60)
                            {
                                if (j < 50)
                                {
                                    if (j < 45)
                                    {
                                        if (j < 42)
                                        {
                                            if (j < 41)
                                            {
                                                return _P40;
                                            }
                                            else
                                            {
                                                return _P41;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 43)
                                            {
                                                return _P42;
                                            }
                                            else
                                            {
                                                if (j < 44)
                                                {
                                                    return _P43;
                                                }
                                                else
                                                {
                                                    return _P44;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 47)
                                        {
                                            if (j < 46)
                                            {
                                                return _P45;
                                            }
                                            else
                                            {
                                                return _P46;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 48)
                                            {
                                                return _P47;
                                            }
                                            else
                                            {
                                                if (j < 49)
                                                {
                                                    return _P48;
                                                }
                                                else
                                                {
                                                    return _P49;
                                                }
                                            }
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 55)
                                    {
                                        if (j < 52)
                                        {
                                            if (j < 51)
                                            {
                                                return _P50;
                                            }
                                            else
                                            {
                                                return _P51;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 53)
                                            {
                                                return _P52;
                                            }
                                            else
                                            {
                                                if (j < 54)
                                                {
                                                    return _P53;
                                                }
                                                else
                                                {
                                                    return _P54;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 57)
                                        {
                                            if (j < 56)
                                            {
                                                return _P55;
                                            }
                                            else
                                            {
                                                return _P56;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 58)
                                            {
                                                return _P57;
                                            }
                                            else
                                            {
                                                if (j < 59)
                                                {
                                                    return _P58;
                                                }
                                                else
                                                {
                                                    return _P59;
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            else
                            {
                                if (j < 70)
                                {
                                    if (j < 65)
                                    {
                                        if (j < 62)
                                        {
                                            if (j < 61)
                                            {
                                                return _P60;
                                            }
                                            else
                                            {
                                                return _P61;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 63)
                                            {
                                                return _P62;
                                            }
                                            else
                                            {
                                                if (j < 64)
                                                {
                                                    return _P63;
                                                }
                                                else
                                                {
                                                    return _P64;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 67)
                                        {
                                            if (j < 66)
                                            {
                                                return _P65;
                                            }
                                            else
                                            {
                                                return _P66;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 68)
                                            {
                                                return _P67;
                                            }
                                            else
                                            {
                                                if (j < 69)
                                                {
                                                    return _P68;
                                                }
                                                else
                                                {
                                                    return _P69;
                                                }
                                            }
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 75)
                                    {
                                        if (j < 72)
                                        {
                                            if (j < 71)
                                            {
                                                return _P70;
                                            }
                                            else
                                            {
                                                return _P71;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 73)
                                            {
                                                return _P72;
                                            }
                                            else
                                            {
                                                if (j < 74)
                                                {
                                                    return _P73;
                                                }
                                                else
                                                {
                                                    return _P74;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 77)
                                        {
                                            if (j < 76)
                                            {
                                                return _P75;
                                            }
                                            else
                                            {
                                                return _P76;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 78)
                                            {
                                                return _P77;
                                            }
                                            else
                                            {
                                                if (j < 79)
                                                {
                                                    return _P78;
                                                }
                                                else
                                                {
                                                    return _P79;
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    else
                    {
                        if (j < 120)
                        {
                            if (j < 100)
                            {
                                if (j < 90)
                                {
                                    if (j < 85)
                                    {
                                        if (j < 82)
                                        {
                                            if (j < 81)
                                            {
                                                return _P80;
                                            }
                                            else
                                            {
                                                return _P81;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 83)
                                            {
                                                return _P82;
                                            }
                                            else
                                            {
                                                if (j < 84)
                                                {
                                                    return _P83;
                                                }
                                                else
                                                {
                                                    return _P84;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 87)
                                        {
                                            if (j < 86)
                                            {
                                                return _P85;
                                            }
                                            else
                                            {
                                                return _P86;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 88)
                                            {
                                                return _P87;
                                            }
                                            else
                                            {
                                                if (j < 89)
                                                {
                                                    return _P88;
                                                }
                                                else
                                                {
                                                    return _P89;
                                                }
                                            }
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 95)
                                    {
                                        if (j < 92)
                                        {
                                            if (j < 91)
                                            {
                                                return _P90;
                                            }
                                            else
                                            {
                                                return _P91;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 93)
                                            {
                                                return _P92;
                                            }
                                            else
                                            {
                                                if (j < 94)
                                                {
                                                    return _P93;
                                                }
                                                else
                                                {
                                                    return _P94;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 97)
                                        {
                                            if (j < 96)
                                            {
                                                return _P95;
                                            }
                                            else
                                            {
                                                return _P96;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 98)
                                            {
                                                return _P97;
                                            }
                                            else
                                            {
                                                if (j < 99)
                                                {
                                                    return _P98;
                                                }
                                                else
                                                {
                                                    return _P99;
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            else
                            {
                                if (j < 110)
                                {
                                    if (j < 105)
                                    {
                                        if (j < 102)
                                        {
                                            if (j < 101)
                                            {
                                                return _P100;
                                            }
                                            else
                                            {
                                                return _P101;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 103)
                                            {
                                                return _P102;
                                            }
                                            else
                                            {
                                                if (j < 104)
                                                {
                                                    return _P103;
                                                }
                                                else
                                                {
                                                    return _P104;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 107)
                                        {
                                            if (j < 106)
                                            {
                                                return _P105;
                                            }
                                            else
                                            {
                                                return _P106;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 108)
                                            {
                                                return _P107;
                                            }
                                            else
                                            {
                                                if (j < 109)
                                                {
                                                    return _P108;
                                                }
                                                else
                                                {
                                                    return _P109;
                                                }
                                            }
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 115)
                                    {
                                        if (j < 112)
                                        {
                                            if (j < 111)
                                            {
                                                return _P110;
                                            }
                                            else
                                            {
                                                return _P111;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 113)
                                            {
                                                return _P112;
                                            }
                                            else
                                            {
                                                if (j < 114)
                                                {
                                                    return _P113;
                                                }
                                                else
                                                {
                                                    return _P114;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 117)
                                        {
                                            if (j < 116)
                                            {
                                                return _P115;
                                            }
                                            else
                                            {
                                                return _P116;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 118)
                                            {
                                                return _P117;
                                            }
                                            else
                                            {
                                                if (j < 119)
                                                {
                                                    return _P118;
                                                }
                                                else
                                                {
                                                    return _P119;
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        else
                        {
                            if (j < 140)
                            {
                                if (j < 130)
                                {
                                    if (j < 125)
                                    {
                                        if (j < 122)
                                        {
                                            if (j < 121)
                                            {
                                                return _P120;
                                            }
                                            else
                                            {
                                                return _P121;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 123)
                                            {
                                                return _P122;
                                            }
                                            else
                                            {
                                                if (j < 124)
                                                {
                                                    return _P123;
                                                }
                                                else
                                                {
                                                    return _P124;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 127)
                                        {
                                            if (j < 126)
                                            {
                                                return _P125;
                                            }
                                            else
                                            {
                                                return _P126;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 128)
                                            {
                                                return _P127;
                                            }
                                            else
                                            {
                                                if (j < 129)
                                                {
                                                    return _P128;
                                                }
                                                else
                                                {
                                                    return _P129;
                                                }
                                            }
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 135)
                                    {
                                        if (j < 132)
                                        {
                                            if (j < 131)
                                            {
                                                return _P130;
                                            }
                                            else
                                            {
                                                return _P131;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 133)
                                            {
                                                return _P132;
                                            }
                                            else
                                            {
                                                if (j < 134)
                                                {
                                                    return _P133;
                                                }
                                                else
                                                {
                                                    return _P134;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 137)
                                        {
                                            if (j < 136)
                                            {
                                                return _P135;
                                            }
                                            else
                                            {
                                                return _P136;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 138)
                                            {
                                                return _P137;
                                            }
                                            else
                                            {
                                                if (j < 139)
                                                {
                                                    return _P138;
                                                }
                                                else
                                                {
                                                    return _P139;
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            else
                            {
                                if (j < 150)
                                {
                                    if (j < 145)
                                    {
                                        if (j < 142)
                                        {
                                            if (j < 141)
                                            {
                                                return _P140;
                                            }
                                            else
                                            {
                                                return _P141;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 143)
                                            {
                                                return _P142;
                                            }
                                            else
                                            {
                                                if (j < 144)
                                                {
                                                    return _P143;
                                                }
                                                else
                                                {
                                                    return _P144;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 147)
                                        {
                                            if (j < 146)
                                            {
                                                return _P145;
                                            }
                                            else
                                            {
                                                return _P146;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 148)
                                            {
                                                return _P147;
                                            }
                                            else
                                            {
                                                if (j < 149)
                                                {
                                                    return _P148;
                                                }
                                                else
                                                {
                                                    return _P149;
                                                }
                                            }
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 155)
                                    {
                                        if (j < 152)
                                        {
                                            if (j < 151)
                                            {
                                                return _P150;
                                            }
                                            else
                                            {
                                                return _P151;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 153)
                                            {
                                                return _P152;
                                            }
                                            else
                                            {
                                                if (j < 154)
                                                {
                                                    return _P153;
                                                }
                                                else
                                                {
                                                    return _P154;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 157)
                                        {
                                            if (j < 156)
                                            {
                                                return _P155;
                                            }
                                            else
                                            {
                                                return _P156;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 158)
                                            {
                                                return _P157;
                                            }
                                            else
                                            {
                                                if (j < 159)
                                                {
                                                    return _P158;
                                                }
                                                else
                                                {
                                                    return _P159;
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                else
                {
                    if (j < 240)
                    {
                        if (j < 200)
                        {
                            if (j < 180)
                            {
                                if (j < 170)
                                {
                                    if (j < 165)
                                    {
                                        if (j < 162)
                                        {
                                            if (j < 161)
                                            {
                                                return _P160;
                                            }
                                            else
                                            {
                                                return _P161;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 163)
                                            {
                                                return _P162;
                                            }
                                            else
                                            {
                                                if (j < 164)
                                                {
                                                    return _P163;
                                                }
                                                else
                                                {
                                                    return _P164;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 167)
                                        {
                                            if (j < 166)
                                            {
                                                return _P165;
                                            }
                                            else
                                            {
                                                return _P166;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 168)
                                            {
                                                return _P167;
                                            }
                                            else
                                            {
                                                if (j < 169)
                                                {
                                                    return _P168;
                                                }
                                                else
                                                {
                                                    return _P169;
                                                }
                                            }
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 175)
                                    {
                                        if (j < 172)
                                        {
                                            if (j < 171)
                                            {
                                                return _P170;
                                            }
                                            else
                                            {
                                                return _P171;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 173)
                                            {
                                                return _P172;
                                            }
                                            else
                                            {
                                                if (j < 174)
                                                {
                                                    return _P173;
                                                }
                                                else
                                                {
                                                    return _P174;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 177)
                                        {
                                            if (j < 176)
                                            {
                                                return _P175;
                                            }
                                            else
                                            {
                                                return _P176;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 178)
                                            {
                                                return _P177;
                                            }
                                            else
                                            {
                                                if (j < 179)
                                                {
                                                    return _P178;
                                                }
                                                else
                                                {
                                                    return _P179;
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            else
                            {
                                if (j < 190)
                                {
                                    if (j < 185)
                                    {
                                        if (j < 182)
                                        {
                                            if (j < 181)
                                            {
                                                return _P180;
                                            }
                                            else
                                            {
                                                return _P181;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 183)
                                            {
                                                return _P182;
                                            }
                                            else
                                            {
                                                if (j < 184)
                                                {
                                                    return _P183;
                                                }
                                                else
                                                {
                                                    return _P184;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 187)
                                        {
                                            if (j < 186)
                                            {
                                                return _P185;
                                            }
                                            else
                                            {
                                                return _P186;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 188)
                                            {
                                                return _P187;
                                            }
                                            else
                                            {
                                                if (j < 189)
                                                {
                                                    return _P188;
                                                }
                                                else
                                                {
                                                    return _P189;
                                                }
                                            }
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 195)
                                    {
                                        if (j < 192)
                                        {
                                            if (j < 191)
                                            {
                                                return _P190;
                                            }
                                            else
                                            {
                                                return _P191;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 193)
                                            {
                                                return _P192;
                                            }
                                            else
                                            {
                                                if (j < 194)
                                                {
                                                    return _P193;
                                                }
                                                else
                                                {
                                                    return _P194;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 197)
                                        {
                                            if (j < 196)
                                            {
                                                return _P195;
                                            }
                                            else
                                            {
                                                return _P196;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 198)
                                            {
                                                return _P197;
                                            }
                                            else
                                            {
                                                if (j < 199)
                                                {
                                                    return _P198;
                                                }
                                                else
                                                {
                                                    return _P199;
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        else
                        {
                            if (j < 220)
                            {
                                if (j < 210)
                                {
                                    if (j < 205)
                                    {
                                        if (j < 202)
                                        {
                                            if (j < 201)
                                            {
                                                return _P200;
                                            }
                                            else
                                            {
                                                return _P201;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 203)
                                            {
                                                return _P202;
                                            }
                                            else
                                            {
                                                if (j < 204)
                                                {
                                                    return _P203;
                                                }
                                                else
                                                {
                                                    return _P204;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 207)
                                        {
                                            if (j < 206)
                                            {
                                                return _P205;
                                            }
                                            else
                                            {
                                                return _P206;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 208)
                                            {
                                                return _P207;
                                            }
                                            else
                                            {
                                                if (j < 209)
                                                {
                                                    return _P208;
                                                }
                                                else
                                                {
                                                    return _P209;
                                                }
                                            }
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 215)
                                    {
                                        if (j < 212)
                                        {
                                            if (j < 211)
                                            {
                                                return _P210;
                                            }
                                            else
                                            {
                                                return _P211;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 213)
                                            {
                                                return _P212;
                                            }
                                            else
                                            {
                                                if (j < 214)
                                                {
                                                    return _P213;
                                                }
                                                else
                                                {
                                                    return _P214;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 217)
                                        {
                                            if (j < 216)
                                            {
                                                return _P215;
                                            }
                                            else
                                            {
                                                return _P216;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 218)
                                            {
                                                return _P217;
                                            }
                                            else
                                            {
                                                if (j < 219)
                                                {
                                                    return _P218;
                                                }
                                                else
                                                {
                                                    return _P219;
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            else
                            {
                                if (j < 230)
                                {
                                    if (j < 225)
                                    {
                                        if (j < 222)
                                        {
                                            if (j < 221)
                                            {
                                                return _P220;
                                            }
                                            else
                                            {
                                                return _P221;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 223)
                                            {
                                                return _P222;
                                            }
                                            else
                                            {
                                                if (j < 224)
                                                {
                                                    return _P223;
                                                }
                                                else
                                                {
                                                    return _P224;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 227)
                                        {
                                            if (j < 226)
                                            {
                                                return _P225;
                                            }
                                            else
                                            {
                                                return _P226;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 228)
                                            {
                                                return _P227;
                                            }
                                            else
                                            {
                                                if (j < 229)
                                                {
                                                    return _P228;
                                                }
                                                else
                                                {
                                                    return _P229;
                                                }
                                            }
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 235)
                                    {
                                        if (j < 232)
                                        {
                                            if (j < 231)
                                            {
                                                return _P230;
                                            }
                                            else
                                            {
                                                return _P231;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 233)
                                            {
                                                return _P232;
                                            }
                                            else
                                            {
                                                if (j < 234)
                                                {
                                                    return _P233;
                                                }
                                                else
                                                {
                                                    return _P234;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 237)
                                        {
                                            if (j < 236)
                                            {
                                                return _P235;
                                            }
                                            else
                                            {
                                                return _P236;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 238)
                                            {
                                                return _P237;
                                            }
                                            else
                                            {
                                                if (j < 239)
                                                {
                                                    return _P238;
                                                }
                                                else
                                                {
                                                    return _P239;
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    else
                    {
                        if (j < 280)
                        {
                            if (j < 260)
                            {
                                if (j < 250)
                                {
                                    if (j < 245)
                                    {
                                        if (j < 242)
                                        {
                                            if (j < 241)
                                            {
                                                return _P240;
                                            }
                                            else
                                            {
                                                return _P241;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 243)
                                            {
                                                return _P242;
                                            }
                                            else
                                            {
                                                if (j < 244)
                                                {
                                                    return _P243;
                                                }
                                                else
                                                {
                                                    return _P244;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 247)
                                        {
                                            if (j < 246)
                                            {
                                                return _P245;
                                            }
                                            else
                                            {
                                                return _P246;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 248)
                                            {
                                                return _P247;
                                            }
                                            else
                                            {
                                                if (j < 249)
                                                {
                                                    return _P248;
                                                }
                                                else
                                                {
                                                    return _P249;
                                                }
                                            }
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 255)
                                    {
                                        if (j < 252)
                                        {
                                            if (j < 251)
                                            {
                                                return _P250;
                                            }
                                            else
                                            {
                                                return _P251;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 253)
                                            {
                                                return _P252;
                                            }
                                            else
                                            {
                                                if (j < 254)
                                                {
                                                    return _P253;
                                                }
                                                else
                                                {
                                                    return _P254;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 257)
                                        {
                                            if (j < 256)
                                            {
                                                return _P255;
                                            }
                                            else
                                            {
                                                return _P256;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 258)
                                            {
                                                return _P257;
                                            }
                                            else
                                            {
                                                if (j < 259)
                                                {
                                                    return _P258;
                                                }
                                                else
                                                {
                                                    return _P259;
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            else
                            {
                                if (j < 270)
                                {
                                    if (j < 265)
                                    {
                                        if (j < 262)
                                        {
                                            if (j < 261)
                                            {
                                                return _P260;
                                            }
                                            else
                                            {
                                                return _P261;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 263)
                                            {
                                                return _P262;
                                            }
                                            else
                                            {
                                                if (j < 264)
                                                {
                                                    return _P263;
                                                }
                                                else
                                                {
                                                    return _P264;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 267)
                                        {
                                            if (j < 266)
                                            {
                                                return _P265;
                                            }
                                            else
                                            {
                                                return _P266;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 268)
                                            {
                                                return _P267;
                                            }
                                            else
                                            {
                                                if (j < 269)
                                                {
                                                    return _P268;
                                                }
                                                else
                                                {
                                                    return _P269;
                                                }
                                            }
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 275)
                                    {
                                        if (j < 272)
                                        {
                                            if (j < 271)
                                            {
                                                return _P270;
                                            }
                                            else
                                            {
                                                return _P271;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 273)
                                            {
                                                return _P272;
                                            }
                                            else
                                            {
                                                if (j < 274)
                                                {
                                                    return _P273;
                                                }
                                                else
                                                {
                                                    return _P274;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 277)
                                        {
                                            if (j < 276)
                                            {
                                                return _P275;
                                            }
                                            else
                                            {
                                                return _P276;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 278)
                                            {
                                                return _P277;
                                            }
                                            else
                                            {
                                                if (j < 279)
                                                {
                                                    return _P278;
                                                }
                                                else
                                                {
                                                    return _P279;
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        else
                        {
                            if (j < 300)
                            {
                                if (j < 290)
                                {
                                    if (j < 285)
                                    {
                                        if (j < 282)
                                        {
                                            if (j < 281)
                                            {
                                                return _P280;
                                            }
                                            else
                                            {
                                                return _P281;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 283)
                                            {
                                                return _P282;
                                            }
                                            else
                                            {
                                                if (j < 284)
                                                {
                                                    return _P283;
                                                }
                                                else
                                                {
                                                    return _P284;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 287)
                                        {
                                            if (j < 286)
                                            {
                                                return _P285;
                                            }
                                            else
                                            {
                                                return _P286;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 288)
                                            {
                                                return _P287;
                                            }
                                            else
                                            {
                                                if (j < 289)
                                                {
                                                    return _P288;
                                                }
                                                else
                                                {
                                                    return _P289;
                                                }
                                            }
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 295)
                                    {
                                        if (j < 292)
                                        {
                                            if (j < 291)
                                            {
                                                return _P290;
                                            }
                                            else
                                            {
                                                return _P291;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 293)
                                            {
                                                return _P292;
                                            }
                                            else
                                            {
                                                if (j < 294)
                                                {
                                                    return _P293;
                                                }
                                                else
                                                {
                                                    return _P294;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 297)
                                        {
                                            if (j < 296)
                                            {
                                                return _P295;
                                            }
                                            else
                                            {
                                                return _P296;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 298)
                                            {
                                                return _P297;
                                            }
                                            else
                                            {
                                                if (j < 299)
                                                {
                                                    return _P298;
                                                }
                                                else
                                                {
                                                    return _P299;
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            else
                            {
                                if (j < 310)
                                {
                                    if (j < 305)
                                    {
                                        if (j < 302)
                                        {
                                            if (j < 301)
                                            {
                                                return _P300;
                                            }
                                            else
                                            {
                                                return _P301;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 303)
                                            {
                                                return _P302;
                                            }
                                            else
                                            {
                                                if (j < 304)
                                                {
                                                    return _P303;
                                                }
                                                else
                                                {
                                                    return _P304;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 307)
                                        {
                                            if (j < 306)
                                            {
                                                return _P305;
                                            }
                                            else
                                            {
                                                return _P306;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 308)
                                            {
                                                return _P307;
                                            }
                                            else
                                            {
                                                if (j < 309)
                                                {
                                                    return _P308;
                                                }
                                                else
                                                {
                                                    return _P309;
                                                }
                                            }
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 315)
                                    {
                                        if (j < 312)
                                        {
                                            if (j < 311)
                                            {
                                                return _P310;
                                            }
                                            else
                                            {
                                                return _P311;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 313)
                                            {
                                                return _P312;
                                            }
                                            else
                                            {
                                                if (j < 314)
                                                {
                                                    return _P313;
                                                }
                                                else
                                                {
                                                    return _P314;
                                                }
                                            }
                                        }
                                    }
                                    else
                                    {
                                        if (j < 317)
                                        {
                                            if (j < 316)
                                            {
                                                return _P315;
                                            }
                                            else
                                            {
                                                return _P316;
                                            }
                                        }
                                        else
                                        {
                                            if (j < 318)
                                            {
                                                return _P317;
                                            }
                                            else
                                            {
                                                if (j < 319)
                                                {
                                                    return _P318;
                                                }
                                                else
                                                {
                                                    return _P319;
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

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
                float aspect : TEXCOORD1;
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
                float sx = length(float3(unity_ObjectToWorld._m00, unity_ObjectToWorld._m10, unity_ObjectToWorld._m20));
                float sy = length(float3(unity_ObjectToWorld._m01, unity_ObjectToWorld._m11, unity_ObjectToWorld._m21));
                o.aspect = sx / max(sy, 1e-6);
                return o;
            }

            static const uint preview[320] =
            {
                0x000059, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x1c094c, 0x6d7241, 0x684300, 0x027461,
                0x696177, 0x6e6974, 0x660067, 0x00726f, 0x616863, 0x2e2e74, 0x00002e, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000
            };

            static bool showPreview = false;

            uint wordAt(int j)
            {
                if (showPreview) return preview[j];
                return (uint)round(packedAt(j));
            }

            int cellCode(int index)
            {
                uint n = wordAt(index / 3);
                return (int)((n >> (8u * (uint)(index % 3))) & 255u);
            }

            static const uint dict[128] =
            {
                0x10003200, 0x20187200, 0x201a7200, 0x1000002c, 0x200b972e, 0x100014ba, 0x10000061, 0x10003161,
                0x10003661, 0x201b3661, 0x100036e1, 0x10003761, 0x20003761, 0x20193761, 0x30193761, 0x10003961,
                0x20003961, 0x100039e1, 0x200039e1, 0x301cf9e1, 0x10003a61, 0x10003ae1, 0x100032e2, 0x301a72e2,
                0x200032e3, 0x10003463, 0x20003463, 0x10000064, 0x100032e4, 0x301bb2e4, 0x301cb2e4, 0x10000065,
                0x100034e5, 0x201bb4e5, 0x301bb4e5, 0x10003665, 0x10003765, 0x20003765, 0x3c803765, 0x10003965,
                0x20003965, 0x3c803965, 0x100039e5, 0x200039e5, 0x10000066, 0x301c8366, 0x10000067, 0x100032e7,
                0x200032e7, 0x201bb2e7, 0x301bb2e7, 0x100030e8, 0x301d30e8, 0x100032e8, 0x200032e8, 0x100034e8,
                0x10003968, 0x201a31e9, 0x301a31e9, 0x100032e9, 0x200032e9, 0x10003669, 0x10003769, 0x20003769,
                0x3019f769, 0x200039e9, 0x301d39e9, 0x10003a69, 0x1000006b, 0x3ddbb0eb, 0x1000006c, 0x100032ec,
                0x200032ec, 0x100034ec, 0x100037ec, 0x1000006d, 0x100030ed, 0x301d34ed, 0x1000006e, 0x100030ee,
                0x2000326e, 0x100032ee, 0x3d18f4ee, 0x100037ee, 0x1000006f, 0x2000336f, 0x1000366f, 0x100036ef,
                0x1000376f, 0x2000376f, 0x1000396f, 0x2000396f, 0x10003aef, 0x10000070, 0x10000072, 0x100030f2,
                0x100032f2, 0x100034f2, 0x100037f2, 0x10000073, 0x201a31f3, 0x100032f3, 0x100034f3, 0x200037f3,
                0x10003a73, 0x20003a73, 0x10000074, 0x100032f4, 0x200032f4, 0x301bb2f4, 0x301cb2f4, 0x10003474,
                0x30197474, 0x100034f4, 0x200037f4, 0x10000075, 0x10003775, 0x30193775, 0x10003975, 0x100039f5,
                0x200032f6, 0x201cb2f6, 0x301cf0f7, 0x201b32f7, 0x100034f7, 0x10000079, 0x301d77f9, 0x20003afa
            };

            int headAt(int row)
            {
                return cellCode(row * 2 + 1) | (cellCode(row * 2 + 2) << 8);
            }

            float3 pillColor(int kind, int number)
            {
                if (kind == 2) return float3(0.1878, 0.0176, 0.0343);
                if (kind == 3) return float3(0.2232, 0.2232, 0.2232);
                if (kind == 129) return float3(0.3663, 0.1195, 0.0252);
                if (kind == 130) return float3(0.4793, 0.1329, 0.0232);
                if (kind == 131) return float3(0.6038, 0.1441, 0.0137);
                if (number >= 40) return float3(0.3278, 0.0319, 0.0513);
                if (number >= 30) return float3(0.3231, 0.1221, 0.0212);
                if (number >= 20) return float3(0.1248, 0.0648, 0.3419);
                if (number >= 10) return float3(0.0284, 0.1946, 0.1274);
                return float3(0.0595, 0.1221, 0.3278);
            }

            float3 pillIconColor(int kind, int number)
            {
                if (kind == 2) return float3(0.8714, 0.1301, 0.2122);
                if (kind == 3) return float3(0.5841, 0.5841, 0.5841);
                if (kind == 129) return float3(1.0000, 0.5972, 0.3050);
                if (kind == 130) return float3(1.0000, 0.5395, 0.2346);
                if (kind == 131) return float3(1.0000, 0.4621, 0.1620);
                if (number >= 40) return float3(0.9131, 0.2542, 0.3231);
                if (number >= 30) return float3(0.9131, 0.5271, 0.1946);
                if (number >= 20) return float3(0.4851, 0.3515, 0.9131);
                if (number >= 10) return float3(0.2122, 0.7454, 0.5271);
                return float3(0.2831, 0.3916, 0.8879);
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
                float aspect = i.aspect;

                float2 halfSize = float2(aspect, 1.0) * 0.5;
                float2 q = (uv - 0.5) * float2(aspect, 1.0);
                float radius = min(_Corner, 0.5) * 0.5;
                float2 d = abs(q) - (halfSize - radius);
                float sd = length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - radius;
                float aa = max(fwidth(sd), 1e-5);
                float shape = 1.0 - smoothstep(-aa, aa, sd);

                float gridAspect = 0.8 / _LineSpacing;
                float areaH = min(1.0 - 2.0 * _Padding, max(aspect - 2.0 * _Padding, 0.01) / gridAspect);
                float areaW = areaH * gridAspect;
                float2 areaMin = float2(-areaW * 0.5, -areaH * 0.5);
                float2 p = (q - areaMin) / float2(areaW, areaH);

                int rows = cellCode(0) - 64;
                if (rows < 12 || rows > 32)
                {
                    showPreview = true;
                    rows = cellCode(0) - 64;
                }
                int cols = (uint)(rows * 8 + 2) / 5u;
                int textStart = rows * 2 + 1;
                float2 cellF = float2(p.x, 1.0 - p.y) * float2(cols, rows);
                float2 k = float2(1.0 / 16.0, -_LineSpacing / 8.0);
                float2 dCX = ddx(cellF);
                float2 dCY = ddy(cellF);
                float2 gradX = dCX * k;
                float2 gradY = dCY * k;
                float2 ki = float2(0.5 / (0.92 * 16.0), -_LineSpacing / (0.92 * 16.0));
                float2 gradXi = ddx(cellF) * ki;
                float2 gradYi = ddy(cellF) * ki;
                float2 w = fwidth(cellF);

                float textA = 0.0;
                float3 textC = _TextColor.rgb;
                float pillA = 0.0;
                float3 pillC = float3(0.0, 0.0, 0.0);

                if (p.x >= 0.0 && p.x < 1.0 && p.y >= 0.0 && p.y < 1.0)
                {
                    int col = min((int)floor(cellF.x), cols - 1);
                    int row = min((int)floor(cellF.y), rows - 1);
                    float2 cuv = frac(cellF);

                    int head = headAt(row);
                    int marker = (head >> 10) & 15;
                    float gy = (cuv.y - 0.5) * _LineSpacing + 0.5;
                    float3 accent = rowColor(marker);

                    if (col == 0)
                    {
                        if ((marker & 3) != 0)
                        {
                            int nextMarker = row < rows - 1 ? headAt(row + 1) >> 10 : 0;
                            float top = (marker & 4) != 0 ? -1.0 : 0.12;
                            float bottom = (nextMarker & 4) != 0 ? 2.0 : 0.88;
                            float bx = smoothstep(0.22 - w.x, 0.22 + w.x, cuv.x) * (1.0 - smoothstep(0.52 - w.x, 0.52 + w.x, cuv.x));
                            float by = smoothstep(top - w.y, top + w.y, cuv.y) * (1.0 - smoothstep(bottom - w.y, bottom + w.y, cuv.y));
                            textA = bx * by;
                            textC = accent;
                        }
                    }
                    else if ((marker & 3) != 0 && gy >= 0.0 && gy <= 1.0)
                    {
                        int pos = head & 1023;
                        int end = row < rows - 1 ? headAt(row + 1) & 1023 : 960 - textStart;
                        int target = col - 1;
                        int x = 0;
                        int code = 0;
                        int info = 0;
                        int sub = -1;
                        bool isAccent = (head & 16384) != 0;
                        int wordIndex = -1;
                        uint word = 0;
                        [loop] for (int n = 0; n < 52; n++)
                        {
                            if (pos >= end || x > target) break;
                            int at = pos + textStart;
                            if (at / 3 != wordIndex)
                            {
                                wordIndex = at / 3;
                                word = wordAt(wordIndex);
                            }
                            code = (int)((word >> (8u * (uint)(at % 3))) & 255u);
                            int span = 1;
                            int bytes = 1;
                            if (code == 1)
                            {
                                info = cellCode(at + 1);
                                span = 1 + (info & 15);
                                bytes = 1 + span;
                            }
                            else if (code == 127)
                            {
                                span = 2;
                                bytes = 2;
                            }
                            else if (code >= 128)
                            {
                                span = (int)(dict[code - 128] >> 28) + 1;
                            }
                            else if (code == 2)
                            {
                                isAccent = false;
                            }
                            else if (code == 3)
                            {
                                isAccent = false;
                                span = 0;
                            }
                            if (target < x + span)
                            {
                                sub = target - x;
                                break;
                            }
                            x += span;
                            pos += bytes;
                        }
                        int g = code;
                        if (sub < 0) g = 0;
                        else if (code == 2) g = 58;
                        else if (code >= 128) g = (int)((dict[code - 128] >> (7u * (uint)sub)) & 127u);
                        if (sub >= 0 && code == 1)
                        {
                            int kind = info >> 4;
                            kind = kind < 3 ? kind + 1 : kind + 126;
                            int len = info & 15;
                            int textPos = pos + textStart + 2;
                            int number = 0;
                            if (kind == 1 && len >= 1)
                            {
                                number = cellCode(textPos) - 48;
                                if (len >= 2) number = number * 10 + cellCode(textPos + 1) - 48;
                            }
                            float ts = 0.66;
                            float cw = 0.5 * ts;
                            float pad = 0.07;
                            float iconW = 0.34;
                            float px = (sub + cuv.x) * 0.5;
                            float x0 = 0.03;
                            float pw = pad + iconW + 0.04 + len * cw + pad;
                            float aaP = max(max(w.x * 0.5, w.y * _LineSpacing), 1e-4);
                            float2 pd = abs(float2(px, gy) - float2(x0 + pw * 0.5, 0.5)) - (float2(pw * 0.5, 0.31) - 0.15);
                            float psd = length(max(pd, 0.0)) + min(max(pd.x, pd.y), 0.0) - 0.15;
                            pillA = 1.0 - smoothstep(-aaP, aaP, psd);
                            pillC = pillColor(kind, number);

                            float2 ic = float2(x0 + pad + iconW * 0.5, 0.5);
                            float2 q = float2(px, gy) - ic;
                            float iconA = 0.0;
                            if (kind == 1)
                            {
                                float e = min((q.y + 0.15) * 0.62 - abs(q.x), min(q.y + 0.15, 0.13 - q.y));
                                iconA = smoothstep(-aaP, aaP, e);
                            }
                            else if (kind == 2)
                            {
                                float ring = 0.13 - length(q - float2(0.0, 0.02));
                                float ribbon = min(0.05 - abs(q.x), min(q.y + 0.17, -0.08 - q.y));
                                iconA = smoothstep(-aaP, aaP, max(ring, ribbon));
                            }
                            else
                            {
                                float2 hp = float2(q.x, -q.y + 0.02) / 0.15;
                                float hq = dot(hp, hp) - 1.0;
                                float f = hq * hq * hq - hp.x * hp.x * hp.y * hp.y * hp.y;
                                iconA = smoothstep(0.05, -0.05, f);
                            }

                            float tx0 = x0 + pad + iconW + 0.04;
                            int ci = (int)floor((px - tx0) / cw);
                            float glyphA = 0.0;
                            if (px >= tx0 && ci >= 0 && ci < len)
                            {
                                int gc = cellCode(textPos + ci);
                                float lx = (px - tx0 - ci * cw) / cw;
                                float ly = (gy - 0.5) / ts + 0.5;
                                if (ly >= 0.0 && ly <= 1.0)
                                {
                                    float2 gr = float2(1.0 / (cw * 2.0 * 16.0), -_LineSpacing / (ts * 8.0));
                                    float2 gdx = dCX * gr;
                                    float2 gdy = dCY * gr;
                                    float2 a0 = float2(((gc % 16) + lx) / 16.0, 1.0 - ((gc / 16) + ly) / 8.0);
                                    float bold = 0.045 / 16.0;
                                    glyphA = max(tex2Dgrad(_FontTex, a0, gdx, gdy).a, tex2Dgrad(_FontTex, a0 - float2(bold, 0.0), gdx, gdy).a);
                                }
                            }
                            float3 txtColor = kind == 2 ? float3(1.0000, 0.7157, 0.7913) : float3(1.0, 1.0, 1.0);
                            textA = max(iconA, glyphA) * pillA;
                            textC = iconA > glyphA ? pillIconColor(kind, number) : txtColor;
                        }
                        else if (sub >= 0 && code == 127)
                        {
                            int icon = cellCode(pos + textStart + 1);
                            float2 iuv = float2((sub + cuv.x) * 0.5, gy);
                            iuv = (iuv - 0.5) / 0.92 + 0.5;
                            if (iuv.x >= 0.0 && iuv.x <= 1.0 && iuv.y >= 0.0 && iuv.y <= 1.0)
                            {
                                float2 a = float2(((icon % 16) + iuv.x) / 16.0, 1.0 - ((icon / 16) + iuv.y) / 16.0);
                                float4 t = tex2Dgrad(_IconTex, a, gradXi, gradYi);
                                textA = t.a;
                                textC = t.rgb;
                            }
                        }
                        else if (g > 3 && g != 32 && g < 127)
                        {
                            float2 a = float2(((g % 16) + cuv.x) / 16.0, 1.0 - ((g / 16) + gy) / 8.0);
                            float4 t = tex2Dgrad(_FontTex, a, gradX, gradY);
                            textA = t.a;
                            textC = isAccent ? accent : _TextColor.rgb;
                        }
                    }
                }

                float4 c = _BgColor;
                c.rgb = lerp(c.rgb, pillC * _Brightness, pillA);
                c.a = lerp(c.a, 1.0, pillA);
                c.rgb = lerp(c.rgb, textC * _Brightness, textA);
                c.a = lerp(c.a, 1.0, textA) * shape;
                return c;
            }
            ENDCG
        }
    }
}
