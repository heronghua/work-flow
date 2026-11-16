#!/system/bin/sh
# device_healthy_monitor.sh —— 全模块系统健康持续监控

# ========== 配置 ==========
BASE_DIR="/sdcard/healthy_monitor"
INTERVAL_SEC=3
MAX_FILES=30

# 各模块独立子目录
MEM_DIR="$BASE_DIR/mem"
CPU_DIR="$BASE_DIR/cpu_freq"
GPU_DIR="$BASE_DIR/gpu"
THERMAL_DIR="$BASE_DIR/thermal"
DRAM_DIR="$BASE_DIR/dram"

# 确保目录存在
for d in "$MEM_DIR" "$CPU_DIR" "$GPU_DIR" "$THERMAL_DIR" "$DRAM_DIR"; do
    mkdir -p "$d" 2>/dev/null
done

echo "[INFO] 全模块监控启动 | 间隔: ${INTERVAL_SEC}s | 各模块保留: ${MAX_FILES} 个文件"

# 通用清理函数：保留最新 N 个文件
cleanup() {
    local dir="$1"
    local pattern="$2"
    ls -t "$dir"/$pattern 2>/dev/null | tail -n +$((MAX_FILES + 1)) | while read -r f; do
        rm -f "$f"
    done
}

while true; do
    TS=$(date +%Y%m%d_%H%M%S)

    # ---------- 1. 内存 ----------
    {
        echo "===== dumpsys meminfo @ $(date '+%F %T') ====="
        dumpsys meminfo 2>/dev/null
        echo ""
        echo "===== /proc/meminfo 关键项 ====="
        grep -E "MemTotal|MemFree|MemAvailable|Cached|SwapTotal|SwapFree|Dirty|Writeback" /proc/meminfo 2>/dev/null
        echo ""
        echo "===== top -n 1 (内存 Top 进程) ====="
        top -n 1 -b -o %MEM 2>/dev/null | head -20
    } > "$MEM_DIR/mem_${TS}.txt" 2>&1

    # ---------- 2. CPU 频率（所有核心）----------
    {
        echo "===== CPU freq @ $(date '+%F %T') ====="
        for cpu in /sys/devices/system/cpu/cpu[0-9]*; do
            cur="$cpu/cpufreq/scaling_cur_freq"
            [ -f "$cur" ] && echo "$(basename $cpu): $(cat $cur 2>/dev/null) kHz"
        done
        echo ""
        echo "===== CPU 负载 (top 摘要) ====="
        top -b -c -n 2 -d 1 2>/dev/null | tail -20
    } > "$CPU_DIR/cpu_${TS}.txt" 2>&1

    # ---------- 3. GPU（自适应高通/ARM Mali）----------
    {
        echo "===== GPU @ $(date '+%F %T') ====="
        # 高通路径
        if [ -f /sys/class/kgsl/kgsl-3d0/gpu_busy_percentage ]; then
            val=$(cat /sys/class/kgsl/kgsl-3d0/gpu_busy_percentage 2>/dev/null)
            echo "高通 GPU busy: $((val / 10))%"
            [ -f /sys/class/kgsl/kgsl-3d0/gpuclk ] && echo "GPU 频率: $(cat /sys/class/kgsl/kgsl-3d0/gpuclk 2>/dev/null) Hz"
        fi
        # ARM Mali 路径
        for p in /sys/class/misc/mali0/device/utilization /sys/devices/*.mali/utilization; do
            [ -f "$p" ] && echo "Mali GPU utilization: $(cat $p 2>/dev/null)%" && break
        done
    } > "$GPU_DIR/gpu_${TS}.txt" 2>&1

    # ---------- 4. Thermal（所有 thermal zone）----------
    {
        echo "===== Thermal zones @ $(date '+%F %T') ====="
        for zone in /sys/class/thermal/thermal_zone*; do
            [ -d "$zone" ] || continue
            type=$(cat "$zone/type" 2>/dev/null || echo "unknown")
            temp=$(cat "$zone/temp" 2>/dev/null || echo "N/A")
            echo "$(basename $zone) [$type]: ${temp} (millidegC)"
        done
        echo ""
        echo "===== thermalservice 摘要 ====="
        dumpsys thermalservice 2>/dev/null | head -40
    } > "$THERMAL_DIR/thermal_${TS}.txt" 2>&1

    # ---------- 5. DRAM / DMA-BUF ----------
    {
        echo "===== DRAM / DMA-BUF @ $(date '+%F %T') ====="
        # dumpsys meminfo 中的 DMA-BUF 段
        dumpsys meminfo 2>/dev/null | grep -A5 -i "DMA-BUF\|dmabuf"
        # 内核 dma-buf 汇总（部分设备可用）
        [ -f /sys/kernel/debug/dma_buf/bufinfo ] && head -50 /sys/kernel/debug/dma_buf/bufinfo 2>/dev/null
        # ION（旧设备）
        [ -d /sys/kernel/debug/ion ] && echo "ION heaps:" && ls /sys/kernel/debug/ion/ 2>/dev/null
    } > "$DRAM_DIR/dram_${TS}.txt" 2>&1

    # ---------- 清理旧文件 ----------
    cleanup "$MEM_DIR" "mem_*.txt"
    cleanup "$CPU_DIR" "cpu_*.txt"
    cleanup "$GPU_DIR" "gpu_*.txt"
    cleanup "$THERMAL_DIR" "thermal_*.txt"
    cleanup "$DRAM_DIR" "dram_*.txt"

    sleep "$INTERVAL_SEC"
done
