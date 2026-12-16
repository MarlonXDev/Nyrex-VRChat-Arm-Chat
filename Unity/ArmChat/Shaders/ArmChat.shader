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
                float _Packed[96] : packoffset(c0);
                float _P0 : packoffset(c0);
                float _P1 : packoffset(c1);
                float _P2 : packoffset(c2);
                float _P3 : packoffset(c3);
                float _P4 : packoffset(c4);
                float _P5 : packoffset(c5);
                float _P6 : packoffset(c6);
                float _P7 : packoffset(c7);
                float _P8 : packoffset(c8);
                float _P9 : packoffset(c9);
                float _P10 : packoffset(c10);
                float _P11 : packoffset(c11);
                float _P12 : packoffset(c12);
                float _P13 : packoffset(c13);
                float _P14 : packoffset(c14);
                float _P15 : packoffset(c15);
                float _P16 : packoffset(c16);
                float _P17 : packoffset(c17);
                float _P18 : packoffset(c18);
                float _P19 : packoffset(c19);
                float _P20 : packoffset(c20);
                float _P21 : packoffset(c21);
                float _P22 : packoffset(c22);
                float _P23 : packoffset(c23);
                float _P24 : packoffset(c24);
                float _P25 : packoffset(c25);
                float _P26 : packoffset(c26);
                float _P27 : packoffset(c27);
                float _P28 : packoffset(c28);
                float _P29 : packoffset(c29);
                float _P30 : packoffset(c30);
                float _P31 : packoffset(c31);
                float _P32 : packoffset(c32);
                float _P33 : packoffset(c33);
                float _P34 : packoffset(c34);
                float _P35 : packoffset(c35);
                float _P36 : packoffset(c36);
                float _P37 : packoffset(c37);
                float _P38 : packoffset(c38);
                float _P39 : packoffset(c39);
                float _P40 : packoffset(c40);
                float _P41 : packoffset(c41);
                float _P42 : packoffset(c42);
                float _P43 : packoffset(c43);
                float _P44 : packoffset(c44);
                float _P45 : packoffset(c45);
                float _P46 : packoffset(c46);
                float _P47 : packoffset(c47);
                float _P48 : packoffset(c48);
                float _P49 : packoffset(c49);
                float _P50 : packoffset(c50);
                float _P51 : packoffset(c51);
                float _P52 : packoffset(c52);
                float _P53 : packoffset(c53);
                float _P54 : packoffset(c54);
                float _P55 : packoffset(c55);
                float _P56 : packoffset(c56);
                float _P57 : packoffset(c57);
                float _P58 : packoffset(c58);
                float _P59 : packoffset(c59);
                float _P60 : packoffset(c60);
                float _P61 : packoffset(c61);
                float _P62 : packoffset(c62);
                float _P63 : packoffset(c63);
                float _P64 : packoffset(c64);
                float _P65 : packoffset(c65);
                float _P66 : packoffset(c66);
                float _P67 : packoffset(c67);
                float _P68 : packoffset(c68);
                float _P69 : packoffset(c69);
                float _P70 : packoffset(c70);
                float _P71 : packoffset(c71);
                float _P72 : packoffset(c72);
                float _P73 : packoffset(c73);
                float _P74 : packoffset(c74);
                float _P75 : packoffset(c75);
                float _P76 : packoffset(c76);
                float _P77 : packoffset(c77);
                float _P78 : packoffset(c78);
                float _P79 : packoffset(c79);
                float _P80 : packoffset(c80);
                float _P81 : packoffset(c81);
                float _P82 : packoffset(c82);
                float _P83 : packoffset(c83);
                float _P84 : packoffset(c84);
                float _P85 : packoffset(c85);
                float _P86 : packoffset(c86);
                float _P87 : packoffset(c87);
                float _P88 : packoffset(c88);
                float _P89 : packoffset(c89);
                float _P90 : packoffset(c90);
                float _P91 : packoffset(c91);
                float _P92 : packoffset(c92);
                float _P93 : packoffset(c93);
                float _P94 : packoffset(c94);
                float _P95 : packoffset(c95);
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

            int cellCode(int index)
            {
                uint n = (uint)round(_Packed[index / 3]);
                return (int)((n >> (8u * (uint)(index % 3))) & 255u);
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
                float areaW = min(areaH * 1.7777777777777777 / _LineSpacing, _Aspect - 2.0 * _Padding);
                float2 areaMin = float2(-areaW * 0.5, -areaH * 0.5);
                float2 p = (q - areaMin) / float2(areaW, areaH);

                float2 cellF = float2(p.x, 1.0 - p.y) * float2(32.0, 9.0);
                float2 k = float2(1.0 / 16.0, -_LineSpacing / 8.0);
                float2 gradX = ddx(cellF) * k;
                float2 gradY = ddy(cellF) * k;
                float2 w = fwidth(cellF);

                float textA = 0.0;
                float3 textC = _TextColor.rgb;

                if (p.x >= 0.0 && p.x < 1.0 && p.y >= 0.0 && p.y < 1.0)
                {
                    int col = min((int)floor(cellF.x), 31);
                    int row = min((int)floor(cellF.y), 8);
                    float2 cuv = frac(cellF);

                    int marker = cellCode(row * 32);
                    float3 accent = rowColor(marker);

                    if (col == 0)
                    {
                        if ((marker & 3) != 0)
                        {
                            int nextMarker = row < 8 ? cellCode((row + 1) * 32) : 0;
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
                        int code = cellCode(row * 32 + col);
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
