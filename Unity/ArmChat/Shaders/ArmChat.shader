Shader "NyrexFur/ArmChat"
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
            static float gPacked[120];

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

            int cellCode(int index)
            {
                uint n = (uint)round(gPacked[index / 3]);
                return (int)((n >> (8u * (uint)(index % 3))) & 255u);
            }

            bool isPillStart(int c)
            {
                return c == 1 || c == 2 || c == 3 || c == 129 || c == 130 || c == 131;
            }

            bool isPlain(int c)
            {
                return c >= 4 && c < 127;
            }

            float3 pillColor(int kind, int number)
            {
                if (kind == 2) return float3(0.9047, 0.0497, 0.1559);
                if (kind == 3) return float3(0.2705, 0.2705, 0.3050);
                if (kind == 129) return float3(1.0000, 0.4508, 0.0630);
                if (kind == 130) return float3(1.0000, 0.2831, 0.0176);
                if (kind == 131) return float3(1.0000, 0.1441, 0.0000);
                if (number >= 40) return float3(0.8632, 0.0578, 0.0578);
                if (number >= 30) return float3(0.9131, 0.3419, 0.0033);
                if (number >= 20) return float3(0.3278, 0.1070, 0.9216);
                if (number >= 10) return float3(0.0284, 0.4851, 0.2664);
                return float3(0.1070, 0.2016, 0.9560);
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
                gPacked[0] = _P0;
                gPacked[1] = _P1;
                gPacked[2] = _P2;
                gPacked[3] = _P3;
                gPacked[4] = _P4;
                gPacked[5] = _P5;
                gPacked[6] = _P6;
                gPacked[7] = _P7;
                gPacked[8] = _P8;
                gPacked[9] = _P9;
                gPacked[10] = _P10;
                gPacked[11] = _P11;
                gPacked[12] = _P12;
                gPacked[13] = _P13;
                gPacked[14] = _P14;
                gPacked[15] = _P15;
                gPacked[16] = _P16;
                gPacked[17] = _P17;
                gPacked[18] = _P18;
                gPacked[19] = _P19;
                gPacked[20] = _P20;
                gPacked[21] = _P21;
                gPacked[22] = _P22;
                gPacked[23] = _P23;
                gPacked[24] = _P24;
                gPacked[25] = _P25;
                gPacked[26] = _P26;
                gPacked[27] = _P27;
                gPacked[28] = _P28;
                gPacked[29] = _P29;
                gPacked[30] = _P30;
                gPacked[31] = _P31;
                gPacked[32] = _P32;
                gPacked[33] = _P33;
                gPacked[34] = _P34;
                gPacked[35] = _P35;
                gPacked[36] = _P36;
                gPacked[37] = _P37;
                gPacked[38] = _P38;
                gPacked[39] = _P39;
                gPacked[40] = _P40;
                gPacked[41] = _P41;
                gPacked[42] = _P42;
                gPacked[43] = _P43;
                gPacked[44] = _P44;
                gPacked[45] = _P45;
                gPacked[46] = _P46;
                gPacked[47] = _P47;
                gPacked[48] = _P48;
                gPacked[49] = _P49;
                gPacked[50] = _P50;
                gPacked[51] = _P51;
                gPacked[52] = _P52;
                gPacked[53] = _P53;
                gPacked[54] = _P54;
                gPacked[55] = _P55;
                gPacked[56] = _P56;
                gPacked[57] = _P57;
                gPacked[58] = _P58;
                gPacked[59] = _P59;
                gPacked[60] = _P60;
                gPacked[61] = _P61;
                gPacked[62] = _P62;
                gPacked[63] = _P63;
                gPacked[64] = _P64;
                gPacked[65] = _P65;
                gPacked[66] = _P66;
                gPacked[67] = _P67;
                gPacked[68] = _P68;
                gPacked[69] = _P69;
                gPacked[70] = _P70;
                gPacked[71] = _P71;
                gPacked[72] = _P72;
                gPacked[73] = _P73;
                gPacked[74] = _P74;
                gPacked[75] = _P75;
                gPacked[76] = _P76;
                gPacked[77] = _P77;
                gPacked[78] = _P78;
                gPacked[79] = _P79;
                gPacked[80] = _P80;
                gPacked[81] = _P81;
                gPacked[82] = _P82;
                gPacked[83] = _P83;
                gPacked[84] = _P84;
                gPacked[85] = _P85;
                gPacked[86] = _P86;
                gPacked[87] = _P87;
                gPacked[88] = _P88;
                gPacked[89] = _P89;
                gPacked[90] = _P90;
                gPacked[91] = _P91;
                gPacked[92] = _P92;
                gPacked[93] = _P93;
                gPacked[94] = _P94;
                gPacked[95] = _P95;
                gPacked[96] = _P96;
                gPacked[97] = _P97;
                gPacked[98] = _P98;
                gPacked[99] = _P99;
                gPacked[100] = _P100;
                gPacked[101] = _P101;
                gPacked[102] = _P102;
                gPacked[103] = _P103;
                gPacked[104] = _P104;
                gPacked[105] = _P105;
                gPacked[106] = _P106;
                gPacked[107] = _P107;
                gPacked[108] = _P108;
                gPacked[109] = _P109;
                gPacked[110] = _P110;
                gPacked[111] = _P111;
                gPacked[112] = _P112;
                gPacked[113] = _P113;
                gPacked[114] = _P114;
                gPacked[115] = _P115;
                gPacked[116] = _P116;
                gPacked[117] = _P117;
                gPacked[118] = _P118;
                gPacked[119] = _P119;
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

                float2 cellF = float2(p.x, 1.0 - p.y) * float2(24.0, 15.0);
                float2 k = float2(1.0 / 16.0, -_LineSpacing / 8.0);
                float2 gradX = ddx(cellF) * k;
                float2 gradY = ddy(cellF) * k;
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
                    int col = min((int)floor(cellF.x), 23);
                    int row = min((int)floor(cellF.y), 14);
                    float2 cuv = frac(cellF);

                    int marker = cellCode(row * 24);
                    float3 accent = rowColor(marker);

                    if (col == 0)
                    {
                        if ((marker & 3) != 0)
                        {
                            int nextMarker = row < 14 ? cellCode((row + 1) * 24) : 0;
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
                        int rowBase = row * 24;
                        int code = cellCode(rowBase + col);
                        int prev = cellCode(rowBase + col - 1);
                        int pillStart = -1;
                        if (isPillStart(code) && prev != 127)
                        {
                            pillStart = col;
                        }
                        else if (isPlain(code))
                        {
                            [loop] for (int k = 1; k <= 4; k++)
                            {
                                int cc = col - k;
                                if (cc < 1) break;
                                int ck = cellCode(rowBase + cc);
                                int pk = cc > 1 ? cellCode(rowBase + cc - 1) : 0;
                                if (isPillStart(ck) && pk != 127)
                                {
                                    pillStart = cc;
                                    break;
                                }
                                if (!isPlain(ck)) break;
                            }
                        }
                        int icon = -1;
                        float half = 0.0;
                        if (code == 127 && col < 23)
                        {
                            icon = cellCode(row * 24 + col + 1);
                        }
                        else if (prev == 127 && col > 1)
                        {
                            icon = code;
                            half = 1.0;
                        }
                        bool isAccent = code >= 128;
                        int g = isAccent ? code - 128 : code;
                        if (pillStart >= 0)
                        {
                            int kind = cellCode(rowBase + pillStart);
                            int len = 0;
                            [loop] for (int k2 = 1; k2 <= 4; k2++)
                            {
                                if (pillStart + k2 > 23) break;
                                if (!isPlain(cellCode(rowBase + pillStart + k2))) break;
                                len = k2;
                            }
                            int number = 0;
                            if (kind == 1 && len >= 1)
                            {
                                number = cellCode(rowBase + pillStart + 1) - 48;
                                if (len >= 2) number = number * 10 + cellCode(rowBase + pillStart + 2) - 48;
                            }
                            float gy = (cuv.y - 0.5) * _LineSpacing + 0.5;
                            float px = (col - pillStart + cuv.x) * 0.5;
                            float pw = (len + 1) * 0.5;
                            float aaP = max(max(w.x * 0.5, w.y * _LineSpacing), 1e-4);
                            float2 pd = abs(float2(px, gy) - float2(pw * 0.5, 0.5)) - (float2(pw * 0.5 - 0.035, 0.34) - 0.16);
                            float psd = length(max(pd, 0.0)) + min(max(pd.x, pd.y), 0.0) - 0.16;
                            pillA = 1.0 - smoothstep(-aaP, aaP, psd);
                            pillC = pillColor(kind, number);
                            textC = float3(1.0, 1.0, 1.0);
                            if (col == pillStart)
                            {
                                float sx = px - 0.27;
                                if (kind == 1)
                                {
                                    float e = min((gy - 0.33) * 0.55 - abs(sx), min(gy - 0.33, 0.66 - gy));
                                    textA = smoothstep(-aaP, aaP, e);
                                }
                                else if (kind == 2)
                                {
                                    float e = 0.15 - length(float2(sx, gy - 0.47));
                                    textA = smoothstep(-aaP, aaP, e);
                                }
                                else
                                {
                                    float2 hp = float2(sx, 0.47 - gy) / 0.17;
                                    float q = dot(hp, hp) - 1.0;
                                    float f = q * q * q - hp.x * hp.x * hp.y * hp.y * hp.y;
                                    textA = smoothstep(0.04, -0.04, f);
                                }
                            }
                            else
                            {
                                float2 tc = (float2(cuv.x, gy) - 0.5) / 0.8 + 0.5;
                                if (tc.x >= 0.0 && tc.x <= 1.0 && tc.y >= 0.0 && tc.y <= 1.0)
                                {
                                    float2 a = float2(((g % 16) + tc.x) / 16.0, 1.0 - ((g / 16) + tc.y) / 8.0);
                                    textA = tex2Dgrad(_FontTex, a, gradX / 0.8, gradY / 0.8).a;
                                }
                            }
                        }
                        else if (icon >= 0)
                        {
                            float2 iuv = float2((half + cuv.x) * 0.5, (cuv.y - 0.5) * _LineSpacing + 0.5);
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
