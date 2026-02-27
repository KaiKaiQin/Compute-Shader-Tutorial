Shader "Custom/Ocean"
{
    Properties
    {
        //Global
        _D_NearFar("CameraDistanceMask CloseFar", 2D) = "white" {}
        
        //Normal
        _N_FoamDNStrength("WaterFoamDetail NormalStrength", Range(0, 1)) = 1.0
        _N_SurfaceDNStrength("WaterSurface Detail NormalStrength", Range(0, 1)) = 1.0
        
        //Smoothness
        _S_Level("Smoothness Level", Float) = 0.95
        _S_FarLevel("Far Smoothness Level", Float) = 0.25
        _S_MDOffset("MicroDetail Smoothness Offset", Range(0, 1)) = 0.1
        _S_FOffset("Foam Smoothness Offset", Float) = 0.1
        
        //Foam
        _F_Tiling("Foam Tilling", Float) = 16.0
        _F_ScrollSpeed("Foam Scroll Speed", Float) = 0.1
        _F_BaseLevel("Foam Base Level", Float) = 0.025
        _F_Contrast("Foam Contrast", Float) = 0.65
        _F_ShoreIntensity("Foam Shore Intensity", Float) = 0.5

        //Transmission
        _T_BreakupTiling("OceanNoises Tiling", Float) = 0.1

        //Foma Weights
        _M_CoarselWeight("Coarse1 Foam Mask Weight", Range(0, 1)) = 1.0
        _M_Coarse2Weight("Coarse2 Foam Mask Weight", Range(0, 1)) = 1.0
        _M_Detail1Weight("Detail1 Foam Mask Weight", Range(0, 1)) = 1.0
        _M_Detail2Weight("Detail2 Foam Mask Weight", Range(0, 1)) = 1.0
        _M_InteractiveWeight("InteractiveFFT Foam Mask Weight", Range(0, 1)) = 1.0
        _M_DecalWeight("Wave Decal Foam Mask Weight", Range(0, 1)) = 1.0

    }

    SubShader
    {
        Tags { "RenderType" = "Opaque" }
        LOD 200

        CGPROGRAM
        #pragma surface surf Standard fullforwardshadows
        #pragma target 3.0

        // Global
        sampler2D _D_NearFar;
        
        // Normal
        float _N_FoamDNStrength;
        float _N_SurfaceDNStrength;
        
        // Smoothness
        float _S_Level;
        float _S_FarLevel;
        float _S_MDOffset;
        float _S_FOffset;
        
        // Foam
        float _F_Tiling;
        float _F_ScrollSpeed;
        float _F_BaseLevel;
        float _F_Contrast;
        float _F_ShoreIntensity;
        
        // Transmission
        float _T_BreakupTiling;
        
        // Foam Weights
        float _M_CoarselWeight;
        float _M_Coarse2Weight;
        float _M_Detail1Weight;
        float _M_Detail2Weight;
        float _M_InteractiveWeight;
        float _M_DecalWeight;

        struct Input
        {
            // Define input structure here
            float2 uv_D_NearFar;
            float2 uv_NormalMap;
            float2 uv_FoamTex;
            float3 worldPos;
            float3 viewDir;
            float4 screenPos;

            //OCE_VertexShader input
            float waveDecalFoamMask;
            float2 waveDecalNormal;
            float2 vertexOffset;

        };

        // 自定义函数：计算相机距离遮罩
        float getCameraDistanceMask(float nearDist, float farDist)
        {
            float3 worldPos = mul(unity_ObjectToWorld, float4(0, 0, 0, 1)).xyz;
            float cameraDist = distance(_WorldSpaceCameraPos, worldPos);
            
            // 在近距离和远距离之间插值
            return saturate((cameraDist - nearDist) / (farDist - nearDist));
        }

        // Terrain Water Color Raster
        float2 worldPosXZ = IN.worldPos.xz;



         void surf(Input IN, inout SurfaceOutputStandard o)
        {
            //WaveDecal
            float waveDecalFoamMask = IN.waveDecalFoamMask * 0.5;  
            float2 waveDecalNormal = IN.waveDecalNormal;           
            float2 vertexOffset = IN.vertexOffset; 

            float4 D_Nearfar = tex2D(_D_NearFar, IN.uv_D_NearFar);
            D_Nearfar.rg = D_Nearfar.gr;
            
            float nearValue = D_Nearfar.r;
            float farValue = D_Nearfar.g;
            float CameraDistanceMask = getCameraDistanceMask(nearValue, farValue);

            // Terrain Water Color Raster
            float2 worldPosXZ = IN.worldPos.xz;
            // Split - TerrainColor (RGB)
            // worldPosXZ 只有 2 个分量，需要构造 RGB
            float terrainColorR = worldPosXZ.x;  // X → R
            float terrainColorG = worldPosXZ.y;  // Z → G
            float terrainColorB = 0.0;           // 无第三分量，设为 0
            float3 terrainColor = float3(terrainColorR, terrainColorG, terrainColorB);
            float terrainAlpha = IN.worldPos.y; //用 Y(高度) 作为 Alpha

        }
        ENDCG
    }
    FallBack "Diffuse"

}



