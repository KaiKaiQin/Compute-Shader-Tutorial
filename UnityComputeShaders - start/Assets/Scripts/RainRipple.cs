using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class RainRipple : MonoBehaviour
{
    public ComputeShader shader;
    public int texResolution = 1024;

    Renderer rend;
    RenderTexture outputTexture;

    int ripplesHandle;
    int clearHandle;

    // 涟漪结构体 - 与 GPU 端匹配
    struct Ripple
    {
        public Vector2 origin;      // 涟漪中心
        public float startTime;     // 开始时间
        public float speed;         // 扩散速度
        public float maxRadius;     // 最大半径
        public float thickness;     // 环的厚度
    }

    [Header("颜色设置")]
    public Color clearColor = new Color(0.02f, 0.05f, 0.1f, 1f);   // 深蓝色水面
    public Color rippleColor = new Color(0.4f, 0.7f, 1f, 1f);      // 浅蓝色涟漪

    [Header("雨滴设置")]
    public int maxRipples = 50;              // 最大涟漪数量
    public float spawnInterval = 0.1f;       // 生成间隔（秒）
    public float minSpeed = 80f;             // 最小扩散速度
    public float maxSpeed = 150f;            // 最大扩散速度
    public float minMaxRadius = 100f;        // 最小的最大半径
    public float maxMaxRadius = 250f;        // 最大的最大半径
    public float minThickness = 3f;          // 最小环厚度
    public float maxThickness = 10f;         // 最大环厚度

    Ripple[] rippleData;
    ComputeBuffer buffer;
    
    int currentRippleIndex = 0;
    float lastSpawnTime = 0f;

    void Start()
    {
        outputTexture = new RenderTexture(texResolution, texResolution, 0);
        outputTexture.enableRandomWrite = true;
        outputTexture.Create();

        rend = GetComponent<Renderer>();
        rend.enabled = true;

        InitData();
        InitShader();
    }

    private void InitData()
    {
        ripplesHandle = shader.FindKernel("Ripples");

        rippleData = new Ripple[maxRipples];

        // 初始化所有涟漪为无效状态
        for (int i = 0; i < maxRipples; i++)
        {
            rippleData[i].origin = Vector2.zero;
            rippleData[i].startTime = -1000f;  // 设为很早以前，表示无效
            rippleData[i].speed = 100f;
            rippleData[i].maxRadius = 200f;
            rippleData[i].thickness = 5f;
        }
    }

    private void InitShader()
    {
        clearHandle = shader.FindKernel("Clear");

        shader.SetVector("clearColor", clearColor);
        shader.SetVector("rippleColor", rippleColor);
        shader.SetInt("texResolution", texResolution);
        shader.SetInt("rippleCount", maxRipples);

        shader.SetTexture(clearHandle, "Result", outputTexture);
        shader.SetTexture(ripplesHandle, "Result", outputTexture);

        // 结构体大小: origin(2) + startTime(1) + speed(1) + maxRadius(1) + thickness(1) = 6 floats
        int stride = 6 * sizeof(float);
        buffer = new ComputeBuffer(maxRipples, stride);
        buffer.SetData(rippleData);
        shader.SetBuffer(ripplesHandle, "ripplesBuffer", buffer);

        rend.material.SetTexture("_MainTex", outputTexture);
    }

    // 在随机位置添加新涟漪
    void SpawnRandomRipple()
    {
        // 随机位置（留出边缘）
        float margin = 50f;
        rippleData[currentRippleIndex].origin = new Vector2(
            Random.Range(margin, texResolution - margin),
            Random.Range(margin, texResolution - margin)
        );
        
        // 随机参数
        rippleData[currentRippleIndex].startTime = Time.time;
        rippleData[currentRippleIndex].speed = Random.Range(minSpeed, maxSpeed);
        rippleData[currentRippleIndex].maxRadius = Random.Range(minMaxRadius, maxMaxRadius);
        rippleData[currentRippleIndex].thickness = Random.Range(minThickness, maxThickness);

        // 循环索引
        currentRippleIndex = (currentRippleIndex + 1) % maxRipples;

        // 更新 GPU 缓冲区
        buffer.SetData(rippleData);
    }

    private void DispatchKernels()
    {
        shader.Dispatch(clearHandle, texResolution / 8, texResolution / 8, 1);
        shader.SetFloat("time", Time.time);
        shader.Dispatch(ripplesHandle, texResolution / 8, texResolution / 8, 1);
    }

    void Update()
    {
        // 按间隔自动生成涟漪（模拟雨滴）
        if (Time.time - lastSpawnTime > spawnInterval)
        {
            SpawnRandomRipple();
            lastSpawnTime = Time.time;
        }

        DispatchKernels();
    }

    void OnDestroy()
    {
        if (buffer != null)
            buffer.Release();
    }
}
