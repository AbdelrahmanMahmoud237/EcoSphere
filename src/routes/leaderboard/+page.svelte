<script lang="ts">
  import GlassCard from '$lib/components/ui/GlassCard.svelte';
  import { onMount } from 'svelte';
  import { fly, fade, scale } from 'svelte/transition';
  import { quintOut } from 'svelte/easing';

  let leaders = $state<any[]>([]);
  let loading = $state(true);

  async function fetchLeaders() {
    loading = true;
    try {
      const res = await fetch('/api/leaderboard');
      leaders = await res.json();
    } catch (e) {
      console.error(e);
    } finally {
      loading = false;
    }
  }

  onMount(fetchLeaders);

  const rankColors = [
    { bg: 'rgba(234,179,8,0.12)', border: 'rgba(234,179,8,0.3)', text: '#eab308', medal: '🥇' },
    { bg: 'rgba(148,163,184,0.12)', border: 'rgba(148,163,184,0.3)', text: '#94a3b8', medal: '🥈' },
    { bg: 'rgba(180,83,9,0.12)', border: 'rgba(180,83,9,0.3)', text: '#b45309', medal: '🥉' },
  ];
</script>

<div class="max-w-7xl mx-auto px-6 py-12">

  <!-- Header -->
  <div class="text-center mb-16" in:fly={{ y: 24, duration: 700 }}>
    <div class="inline-flex items-center gap-2 px-4 py-1.5 rounded-full mb-5"
      style="background: rgba(234,179,8,0.08); border: 1px solid rgba(234,179,8,0.2);">
      <span class="text-xs font-bold uppercase tracking-widest" style="color: #eab308;">🏆 Global Rankings</span>
    </div>
    <h1 class="text-4xl lg:text-6xl font-black text-white mb-5 leading-tight tracking-tight">Community Leaderboard</h1>
    <p class="text-slate-400 max-w-2xl mx-auto text-lg font-light leading-relaxed">
      Celebrating the heroes of our planet. Every single action brings us closer to a greener world.
    </p>
  </div>

  {#if loading}
    <div class="flex flex-col items-center justify-center py-24 gap-4" in:fade>
      <div class="w-14 h-14 border-4 rounded-full animate-spin"
        style="border-color: rgba(234,179,8,0.15); border-top-color: #eab308;"></div>
      <p class="text-slate-500 text-sm">Loading rankings…</p>
    </div>
  {:else}
    <!-- Top 3 podium -->
    <div class="grid grid-cols-1 md:grid-cols-3 gap-5 mb-10">
      {#each leaders.slice(0, 3) as leader, i}
        {@const rc = rankColors[i]}
        <div in:scale={{ delay: i * 120, duration: 600, easing: quintOut }}>
          <div class="glass-card p-6 relative overflow-hidden group transition-all duration-500 hover:-translate-y-2"
            style="border-color: {rc.border}; box-shadow: 0 0 0 0 transparent;"
            onmouseenter={e => e.currentTarget.style.boxShadow = `0 20px 60px rgba(0,0,0,0.4), 0 0 40px ${rc.bg}`}
            onmouseleave={e => e.currentTarget.style.boxShadow = '0 0 0 0 transparent'}
          >
            <!-- Decorative background -->
            <div class="absolute inset-0 opacity-20 pointer-events-none rounded-[1.5rem]"
              style="background: radial-gradient(ellipse at top right, {rc.bg}, transparent 70%);"></div>
            <!-- Rank number watermark -->
            <div class="absolute -top-4 -right-3 text-[100px] font-black leading-none select-none pointer-events-none"
              style="color: {rc.text}; opacity: 0.06; transition: opacity 0.4s;" >{leader.rank}</div>

            <div class="relative z-10 flex items-start justify-between mb-5">
              <div class="text-3xl animate-float" style="animation-delay: {i * 0.4}s;">{rc.medal}</div>
              <div class="px-2.5 py-1 rounded-full text-[10px] font-black uppercase tracking-wider"
                style="background: {rc.bg}; color: {rc.text}; border: 1px solid {rc.border};">
                #{leader.rank}
              </div>
            </div>

            <!-- Avatar -->
            <div class="w-14 h-14 rounded-2xl flex items-center justify-center text-2xl font-black text-white mb-4 transition-transform duration-300 group-hover:scale-105"
              style="background: linear-gradient(135deg, {rc.bg}, rgba(0,0,0,0.2)); border: 1px solid {rc.border};">
              {leader.name.charAt(0)}
            </div>

            <h3 class="text-white font-bold text-lg mb-1 truncate">{leader.name}</h3>
            <p class="font-black text-xl mb-4" style="color: {rc.text};">{Number(leader.impact).toFixed(1)}<span class="text-sm font-medium ml-1" style="color: {rc.text}; opacity: 0.7;">kg CO₂</span></p>

            <!-- Impact bar -->
            <div class="h-1.5 w-full rounded-full overflow-hidden" style="background: rgba(255,255,255,0.05);">
              <div class="h-full rounded-full transition-all duration-1000"
                style="width: {Math.min(100, (leader.impact / leaders[0].impact) * 100)}%; background: linear-gradient(90deg, {rc.text}, {rc.text}88);"></div>
            </div>
            <p class="text-[11px] text-slate-600 mt-2">{leader.actions_count} deeds · {leader.badges} badges</p>
          </div>
        </div>
      {/each}
    </div>

    <!-- Full table -->
    <div in:fly={{ y: 20, delay: 400, duration: 700 }}>
      <GlassCard class="overflow-hidden">
        <!-- Table header -->
        <div class="grid grid-cols-[40px_1fr_80px_100px] gap-4 px-6 py-4 border-b"
          style="border-color: rgba(255,255,255,0.05);">
          {#each ['#', 'Eco Warrior', 'Deeds', 'CO₂ Offset'] as col, i}
            <span class="text-[11px] text-slate-600 font-bold uppercase tracking-widest {i > 1 ? 'text-right' : ''}">{col}</span>
          {/each}
        </div>

        <div class="divide-y" style="divide-color: rgba(255,255,255,0.03);">
          {#each leaders as leader, i}
            <div
              class="grid grid-cols-[40px_1fr_80px_100px] gap-4 px-6 py-4 items-center transition-all duration-300 cursor-default"
              style="background: transparent;"
              onmouseenter={e => e.currentTarget.style.background = 'rgba(255,255,255,0.02)'}
              onmouseleave={e => e.currentTarget.style.background = 'transparent'}
              in:fly={{ x: -10, delay: i * 50, duration: 400 }}
            >
              <!-- Rank -->
              <span class="text-sm font-black"
                style="color: {i < 3 ? rankColors[i].text : 'rgba(100,116,139,0.8)'};">
                {i < 3 ? rankColors[i].medal : `#${leader.rank}`}
              </span>

              <!-- Name & avatar -->
              <div class="flex items-center gap-3 min-w-0">
                <div class="w-9 h-9 rounded-xl shrink-0 flex items-center justify-center text-sm font-black text-white"
                  style="background: {i < 3 ? `linear-gradient(135deg, ${rankColors[i].bg}, rgba(0,0,0,0.3))` : 'rgba(255,255,255,0.05)'}; border: 1px solid {i < 3 ? rankColors[i].border : 'rgba(255,255,255,0.08)'};  ">
                  {leader.name.charAt(0)}
                </div>
                <span class="text-white font-semibold text-sm truncate">{leader.name}</span>
              </div>

              <!-- Deeds -->
              <span class="text-right text-slate-400 text-sm">{leader.actions_count}</span>

              <!-- Impact -->
              <div class="text-right">
                <span class="text-sm font-black text-primary">{Number(leader.impact).toFixed(1)}</span>
                <span class="text-xs text-slate-600 ml-1">kg</span>
              </div>
            </div>
          {/each}
        </div>
      </GlassCard>
    </div>
  {/if}
</div>
