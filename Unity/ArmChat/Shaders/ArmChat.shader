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

            float packedAt(int j)
            {
                if (j < 60)
                {
                    if (j < 30)
                    {
                        if (j < 15)
                        {
                            if (j < 7)
                            {
                                if (j < 3)
                                {
                                    if (j < 1)
                                    {
                                        return _P0;
                                    }
                                    else
                                    {
                                        if (j < 2)
                                        {
                                            return _P1;
                                        }
                                        else
                                        {
                                            return _P2;
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 5)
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
                                    else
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
                                }
                            }
                            else
                            {
                                if (j < 11)
                                {
                                    if (j < 9)
                                    {
                                        if (j < 8)
                                        {
                                            return _P7;
                                        }
                                        else
                                        {
                                            return _P8;
                                        }
                                    }
                                    else
                                    {
                                        if (j < 10)
                                        {
                                            return _P9;
                                        }
                                        else
                                        {
                                            return _P10;
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 13)
                                    {
                                        if (j < 12)
                                        {
                                            return _P11;
                                        }
                                        else
                                        {
                                            return _P12;
                                        }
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
                        }
                        else
                        {
                            if (j < 22)
                            {
                                if (j < 18)
                                {
                                    if (j < 16)
                                    {
                                        return _P15;
                                    }
                                    else
                                    {
                                        if (j < 17)
                                        {
                                            return _P16;
                                        }
                                        else
                                        {
                                            return _P17;
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 20)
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
                                    else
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
                                }
                            }
                            else
                            {
                                if (j < 26)
                                {
                                    if (j < 24)
                                    {
                                        if (j < 23)
                                        {
                                            return _P22;
                                        }
                                        else
                                        {
                                            return _P23;
                                        }
                                    }
                                    else
                                    {
                                        if (j < 25)
                                        {
                                            return _P24;
                                        }
                                        else
                                        {
                                            return _P25;
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 28)
                                    {
                                        if (j < 27)
                                        {
                                            return _P26;
                                        }
                                        else
                                        {
                                            return _P27;
                                        }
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
                    }
                    else
                    {
                        if (j < 45)
                        {
                            if (j < 37)
                            {
                                if (j < 33)
                                {
                                    if (j < 31)
                                    {
                                        return _P30;
                                    }
                                    else
                                    {
                                        if (j < 32)
                                        {
                                            return _P31;
                                        }
                                        else
                                        {
                                            return _P32;
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 35)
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
                                    else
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
                                }
                            }
                            else
                            {
                                if (j < 41)
                                {
                                    if (j < 39)
                                    {
                                        if (j < 38)
                                        {
                                            return _P37;
                                        }
                                        else
                                        {
                                            return _P38;
                                        }
                                    }
                                    else
                                    {
                                        if (j < 40)
                                        {
                                            return _P39;
                                        }
                                        else
                                        {
                                            return _P40;
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 43)
                                    {
                                        if (j < 42)
                                        {
                                            return _P41;
                                        }
                                        else
                                        {
                                            return _P42;
                                        }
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
                        }
                        else
                        {
                            if (j < 52)
                            {
                                if (j < 48)
                                {
                                    if (j < 46)
                                    {
                                        return _P45;
                                    }
                                    else
                                    {
                                        if (j < 47)
                                        {
                                            return _P46;
                                        }
                                        else
                                        {
                                            return _P47;
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 50)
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
                                    else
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
                                }
                            }
                            else
                            {
                                if (j < 56)
                                {
                                    if (j < 54)
                                    {
                                        if (j < 53)
                                        {
                                            return _P52;
                                        }
                                        else
                                        {
                                            return _P53;
                                        }
                                    }
                                    else
                                    {
                                        if (j < 55)
                                        {
                                            return _P54;
                                        }
                                        else
                                        {
                                            return _P55;
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 58)
                                    {
                                        if (j < 57)
                                        {
                                            return _P56;
                                        }
                                        else
                                        {
                                            return _P57;
                                        }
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
                }
                else
                {
                    if (j < 90)
                    {
                        if (j < 75)
                        {
                            if (j < 67)
                            {
                                if (j < 63)
                                {
                                    if (j < 61)
                                    {
                                        return _P60;
                                    }
                                    else
                                    {
                                        if (j < 62)
                                        {
                                            return _P61;
                                        }
                                        else
                                        {
                                            return _P62;
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 65)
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
                                    else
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
                                }
                            }
                            else
                            {
                                if (j < 71)
                                {
                                    if (j < 69)
                                    {
                                        if (j < 68)
                                        {
                                            return _P67;
                                        }
                                        else
                                        {
                                            return _P68;
                                        }
                                    }
                                    else
                                    {
                                        if (j < 70)
                                        {
                                            return _P69;
                                        }
                                        else
                                        {
                                            return _P70;
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 73)
                                    {
                                        if (j < 72)
                                        {
                                            return _P71;
                                        }
                                        else
                                        {
                                            return _P72;
                                        }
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
                        }
                        else
                        {
                            if (j < 82)
                            {
                                if (j < 78)
                                {
                                    if (j < 76)
                                    {
                                        return _P75;
                                    }
                                    else
                                    {
                                        if (j < 77)
                                        {
                                            return _P76;
                                        }
                                        else
                                        {
                                            return _P77;
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 80)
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
                                    else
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
                                }
                            }
                            else
                            {
                                if (j < 86)
                                {
                                    if (j < 84)
                                    {
                                        if (j < 83)
                                        {
                                            return _P82;
                                        }
                                        else
                                        {
                                            return _P83;
                                        }
                                    }
                                    else
                                    {
                                        if (j < 85)
                                        {
                                            return _P84;
                                        }
                                        else
                                        {
                                            return _P85;
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 88)
                                    {
                                        if (j < 87)
                                        {
                                            return _P86;
                                        }
                                        else
                                        {
                                            return _P87;
                                        }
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
                    }
                    else
                    {
                        if (j < 105)
                        {
                            if (j < 97)
                            {
                                if (j < 93)
                                {
                                    if (j < 91)
                                    {
                                        return _P90;
                                    }
                                    else
                                    {
                                        if (j < 92)
                                        {
                                            return _P91;
                                        }
                                        else
                                        {
                                            return _P92;
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 95)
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
                                    else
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
                                }
                            }
                            else
                            {
                                if (j < 101)
                                {
                                    if (j < 99)
                                    {
                                        if (j < 98)
                                        {
                                            return _P97;
                                        }
                                        else
                                        {
                                            return _P98;
                                        }
                                    }
                                    else
                                    {
                                        if (j < 100)
                                        {
                                            return _P99;
                                        }
                                        else
                                        {
                                            return _P100;
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 103)
                                    {
                                        if (j < 102)
                                        {
                                            return _P101;
                                        }
                                        else
                                        {
                                            return _P102;
                                        }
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
                        }
                        else
                        {
                            if (j < 112)
                            {
                                if (j < 108)
                                {
                                    if (j < 106)
                                    {
                                        return _P105;
                                    }
                                    else
                                    {
                                        if (j < 107)
                                        {
                                            return _P106;
                                        }
                                        else
                                        {
                                            return _P107;
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 110)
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
                                    else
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
                                }
                            }
                            else
                            {
                                if (j < 116)
                                {
                                    if (j < 114)
                                    {
                                        if (j < 113)
                                        {
                                            return _P112;
                                        }
                                        else
                                        {
                                            return _P113;
                                        }
                                    }
                                    else
                                    {
                                        if (j < 115)
                                        {
                                            return _P114;
                                        }
                                        else
                                        {
                                            return _P115;
                                        }
                                    }
                                }
                                else
                                {
                                    if (j < 118)
                                    {
                                        if (j < 117)
                                        {
                                            return _P116;
                                        }
                                        else
                                        {
                                            return _P117;
                                        }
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

            static const uint preview[120] =
            {
                0x000019, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000,
                0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x000000, 0x0e0926, 0x6d7241, 0x684300, 0x027461,
                0x696177, 0x6e6974, 0x660067, 0x00726f, 0x616863, 0x2e2e74, 0x00002e, 0x000000, 0x000000, 0x000000,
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

                int rows = cellCode(0);
                if (rows < 12 || rows > 32)
                {
                    showPreview = true;
                    rows = cellCode(0);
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
                    int marker = (head >> 9) & 15;
                    float gy = (cuv.y - 0.5) * _LineSpacing + 0.5;
                    float3 accent = rowColor(marker);

                    if (col == 0)
                    {
                        if ((marker & 3) != 0)
                        {
                            int nextMarker = row < rows - 1 ? headAt(row + 1) >> 9 : 0;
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
                        int pos = head & 511;
                        int end = row < rows - 1 ? headAt(row + 1) & 511 : 360 - textStart;
                        int target = col - 1;
                        int x = 0;
                        int code = 0;
                        int info = 0;
                        int sub = -1;
                        bool isAccent = (head & 8192) != 0;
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
