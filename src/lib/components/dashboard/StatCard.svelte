<script lang="ts">
  let { title, value, unit, icon, trend = "" } = $props();
</script>

<div class="glass-card glass-hover p-5 flex flex-col gap-2 relative overflow-hidden">
  <!-- Top shimmer line -->
  <div class="absolute top-0 left-0 right-0 h-[2px] rounded-t-2xl"
    style="background: linear-gradient(90deg, transparent, rgba(16,185,129,0.5), transparent);"></div>

  <div class="flex items-center justify-between mb-1">
    <span class="text-slate-400 text-xs font-semibold uppercase tracking-widest">{title}</span>
    <div class="w-9 h-9 rounded-xl flex items-center justify-center transition-transform duration-300 hover:scale-110"
      style="background: rgba(16,185,129,0.1); color: #10b981;">
      {@render icon()}
    </div>
  </div>

  <div class="flex items-baseline gap-1.5 mt-1">
    <span class="text-3xl font-black text-white stat-number tracking-tight">{value}</span>
    <span class="text-slate-500 text-sm font-medium">{unit}</span>
  </div>

  {#if trend}
    <div class="flex items-center gap-2 mt-2">
      <span class="text-xs font-bold px-2 py-0.5 rounded-full"
        style="background: rgba(16,185,129,0.1); color: #10b981;">
        {trend}
      </span>
      <span class="text-slate-600 text-xs">vs last month</span>
    </div>
  {/if}
</div>
