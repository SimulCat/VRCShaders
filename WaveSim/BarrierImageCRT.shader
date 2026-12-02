Shader"Murpheus/Wave/Barrier Image CRT"
{
    Properties
    {
        _Color("Barrier Colour", color) = (1, 1, 1, 1)
        _ColourWall("Colour Wall", color) = (0, 0, 1, 0)
        _ColourDamp("Colour Damp", color) = (0, 1, 0, 0)
        _BorderWidth("Border Pixels", Integer) = 16


        _SlitCount("Slit Count",Integer) = 2
        _SlitWidth("Slit Width", float) = 12.0
        _SlitPitch("Slit Pitch",float) = 448
        _SlitOffset("Slit Offset", float) = 0
        _SlitThickness("Slit Thickness", float) = 0
    }

CGINCLUDE

    #include "UnityCustomRenderTexture.cginc"

    #define M(U) tex2D(_MomentumMap, float2(U))
    
        float4 _Color;
        float4 _ColourWall;
        float4 _ColourDamp;
        int _BorderWidth;

        int _SlitCount;
        float _SlitPitch;
        float _SlitWidth;
        float _SlitOffset;
        float _SlitThickness;

float4 frag(v2f_customrendertexture i) : SV_Target
{
    float2 pos = i.globalTexcoord.xy;
    _SlitCount = max(1,_SlitCount);
    // Pixel Positions
    int xPixel = (int)(floor(pos.x * _CustomRenderTextureWidth));
    int xPixelNext = min(_CustomRenderTextureWidth - 1, xPixel + 1);
    int yPixel = (int)(floor(pos.y * _CustomRenderTextureHeight));
    // See if pixel in border
    int borderDistance = min(min(yPixel, _CustomRenderTextureHeight - 1 - yPixel), min(xPixel, _CustomRenderTextureWidth - 1 - xPixel));
    float borderDelta = max(_BorderWidth-borderDistance, 0);
    borderDelta = borderDelta/_BorderWidth;

    // See if pixel within barrier x zone
    float halfThick = _SlitThickness * 0.5;
    int nextPixelInBarrierZone = (int)((xPixelNext > (_SlitOffset - halfThick)) && (xPixelNext < (_SlitOffset + halfThick)));
    int inBarrierZone = (int)((xPixel > (_SlitOffset - halfThick)) && (xPixel < (_SlitOffset + halfThick)));

    float halfTankWidth = _CustomRenderTextureHeight * 0.5f;
    float pixelPosY = halfTankWidth-yPixel;
    int atSlitFront = (int)(xPixel == (_SlitOffset + halfThick));

    float halfGratingWidth = ((_SlitPitch * _SlitCount-1) + _SlitWidth)*0.5f;
    float leftSlitCenter = -0.5*(_SlitCount - 1)*_SlitPitch;
    float gratingLeftEdge = leftSlitCenter - (_SlitWidth*0.5f);
    // find slitCenter to right-most position
    int beforeBarrier = (int)((nextPixelInBarrierZone && (inBarrierZone==0)));// || yPixel == 0 || yPixel >= _CustomRenderTextureHeight - 1);

    float4 outColour = _ColourWall * beforeBarrier + _Color * inBarrierZone + _ColourWall * (int)(xPixel >= _CustomRenderTextureWidth - 1) + _ColourDamp * borderDelta;
    float normPos = frac((pixelPosY-gratingLeftEdge)/ _SlitPitch) * _SlitPitch;
    int validPos = (int)((normPos > _SlitWidth) || (pixelPosY < gratingLeftEdge) || (pixelPosY > -gratingLeftEdge));
    validPos = (int)(validPos || ((beforeBarrier == 0) && (inBarrierZone == 0)));
    int _SlitCount = round(_SlitCount);
    return outColour * validPos;
}



ENDCG

    SubShader
    {
        Cull Off ZWrite Off ZTest Off
        Pass
        {
            Name "Update"
            CGPROGRAM
            #pragma vertex CustomRenderTextureVertexShader
            #pragma fragment frag
            ENDCG
        }

    }
}