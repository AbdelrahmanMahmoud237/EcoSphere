<script lang="ts">
  import StatCard from '$lib/components/dashboard/StatCard.svelte';
  import LogAction from '$lib/components/dashboard/LogAction.svelte';
  import GlassCard from '$lib/components/ui/GlassCard.svelte';
  import { onMount } from 'svelte';
  import { fade, fly, scale, slide } from 'svelte/transition';
  import { quintOut, cubicOut } from 'svelte/easing';

  let totalImpact = $state(0);
  let activities = $state<any[]>([]);
  let loading = $state(true);
  let showCelebration = $state(false);
  let celebrationParticles = $state<number[]>([]);

  async function fetchData() {
    loading = true;
    try {
      const [actionsRes, leaderboardRes] = await Promise.all([
        fetch('/api/actions'),
        fetch('/api/leaderboard')
      ]);
      activities = await actionsRes.json();
      const leaderboard = await leaderboardRes.json();
      const currentUser = leaderboard.find((u: any) => u.id === 'user-1');
      totalImpact = currentUser ? currentUser.impact : 0;
    } catch (e) {
      console.error('Failed to fetch data', e);
    } finally {
      loading = false;
    }
  }

  onMount(fetchData);

  async function handleActionLogged(action: any) {
    // Celebration burst
    celebrationParticles = Array.from({ length: 12 }, (_, i) => i);
    showCelebration = true;
    setTimeout(() => { showCelebration = false; celebrationParticles = []; }, 3500);

    const res = await fetch('/api/actions', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        category: action.category.charAt(0).toUpperCase() + action.category.slice(1),
        amount: `${action.amount}${action.unit || ''}`,
        impact: action.impact,
        icon: getIcon(action.category)
      })
    });
    if (res.ok) await fetchData();
  }

  function getIcon(cat: string) {
    if (cat === 'transport') return '🚗';
    if (cat === 'waste') return '♻️';
    if (cat === 'diet') return '🥗';
    return '💡';
  }

  function timeAgo(ts: string) {
    const diff = Date.now() - new Date(ts).getTime();
    const m = Math.floor(diff / 60000);
    if (m < 1) return 'Just now';
    if (m < 60) return `${m}m ago`;
    const h = Math.floor(m / 60);
    if (h < 24) return `${h}h ago`;
    return `${Math.floor(h / 24)}d ago`;
  }
</script>

<!-- Celebration overlay -->
{#if showCelebration}
  <div class="fixed inset-0 pointer-events-none z-[200]" transition:fade={{ duration: 300 }}>
    <!-- Full-screen flash -->
    <div class="absolute inset-0"
      style="background: radial-gradient(ellipse 60% 40% at 50% 50%, rgba(16,185,129,0.12), transparent);">
    </div>
    <!-- Central emoji burst -->
    <div class="absolute inset-0 flex items-center justify-center">
      <div class="text-center">
        <div class="text-7xl animate-bounce mb-4">🌱</div>
        <div class="glass-card px-6 py-3 inline-block" in:scale={{ duration: 400 }}>
          <p class="text-primary font-black text-lg">Green Deed Logged! ✓</p>
          <p class="text-slate-400 text-sm">Your planet thanks you.</p>
        </div>
      </div>
      <!-- Floating particles -->
      {#each celebrationParticles as p}
        <div
          class="absolute text-2xl animate-particle"
          style="
            left: {20 + Math.random() * 60}%;
            top: {20 + Math.random() * 60}%;
            animation-delay: {p * 80}ms;
            animation-duration: {1200 + p * 100}ms;
          "
        >{['🌿','✨','🍃','💚','🌍','⚡','🌱','♻️'][p % 8]}</div>
      {/each}
    </div>
  </div>
{/if}

<div class="max-w-7xl mx-auto px-6 py-12 relative">
  <!-- Page header -->
  <div class="mb-10 flex items-start justify-between" in:fly={{ y: 20, duration: 700 }}>
    <div>
      <p class="text-xs text-slate-500 uppercase tracking-widest font-semibold mb-1.5">Personal Dashboard</p>
      <h1 class="text-3xl lg:text-4xl font-black text-white mb-2">Welcome back, Eco Warrior!</h1>
      <p class="text-slate-400 font-light">Your actions today are shaping tomorrow.</p>
    </div>
    <div class="hidden md:flex items-center gap-2 glass-card px-4 py-2.5">
      <div class="w-2 h-2 rounded-full bg-primary animate-pulse"></div>
      <span class="text-xs text-slate-400 font-medium">Live data</span>
    </div>
  </div>

  {#if loading}
    <div class="flex flex-col items-center justify-center py-24 gap-4" in:fade>
      <div class="w-14 h-14 border-4 rounded-full animate-spin"
        style="border-color: rgba(16,185,129,0.15); border-top-color: #10b981;"></div>
      <p class="text-slate-500 text-sm">Loading your eco data…</p>
    </div>
  {:else}
    <!-- Stats Grid -->
    <div class="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-10">
      {#each [
        { title: 'CO₂ Offset', value: totalImpact.toFixed(1), unit: 'kg', trend: '+12%',
          icon: `<svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 2a10 10 0 0 1 10 10c0 5.523-4.477 10-10 10S2 17.523 2 12A10 10 0 0 1 12 2z"/><path d="M2 12h4M18 12h4M12 2v4M12 18v4"/></svg>` },
        { title: 'Trees Equiv.', value: (totalImpact / 20).toFixed(1), unit: 'trees', trend: '+2',
          icon: `<svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 22V12M5 12H19M12 12l-5-5h10l-5 5zM10 17l2-5 2 5"/></svg>` },
        { title: 'Global Rank', value: '#1', unit: 'place', trend: '↑ 1',
          icon: `<svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M8 21V10.5M12 21V3M16 21V14"/></svg>` },
        { title: 'Total Deeds', value: String(activities.length), unit: 'logged', trend: '+1',
          icon: `<svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M13 2L3 14h9l-1 8 10-12h-9l1-8z"/></svg>` }
      ] as stat, i}
        <div in:scale={{ delay: i * 80, duration: 500, easing: quintOut }}>
          <StatCard title={stat.title} value={stat.value} unit={stat.unit} trend={stat.trend}>
            {#snippet icon()}
              {@html stat.icon}
            {/snippet}
          </StatCard>
        </div>
      {/each}
    </div>

    <!-- Main content grid -->
    <div class="grid grid-cols-1 lg:grid-cols-5 gap-6">
      <!-- Log action (left) -->
      <div class="lg:col-span-2" in:fly={{ x: -24, duration: 700, easing: quintOut }}>
        <LogAction onActionLogged={handleActionLogged} />
      </div>

      <!-- Activity timeline (right) -->
      <div class="lg:col-span-3" in:fly={{ x: 24, duration: 700, easing: quintOut }}>
        <GlassCard class="h-full">
          <div class="flex items-center justify-between mb-6">
            <h3 class="text-base font-bold text-white">Action Timeline</h3>
            <span class="text-xs text-slate-500">{activities.length} total</span>
          </div>

          {#if activities.length === 0}
            <div class="flex flex-col items-center justify-center py-16 gap-3 text-center">
              <span class="text-5xl animate-float">🌱</span>
              <p class="text-slate-400 text-sm">No deeds logged yet.<br/>Be the first to make a difference!</p>
            </div>
          {:else}
            <div class="space-y-3 max-h-[480px] overflow-y-auto pr-1"
              style="scrollbar-width: thin; scrollbar-color: rgba(16,185,129,0.2) transparent;">
              {#each activities as activity (activity.id)}
                <div
                  class="flex items-center gap-4 p-4 rounded-2xl border transition-all duration-300 group cursor-default"
                  style="background: rgba(255,255,255,0.02); border-color: rgba(255,255,255,0.05);"
                  onmouseenter={e => {
                    e.currentTarget.style.background = 'rgba(16,185,129,0.04)';
                    e.currentTarget.style.borderColor = 'rgba(16,185,129,0.2)';
                  }}
                  onmouseleave={e => {
                    e.currentTarget.style.background = 'rgba(255,255,255,0.02)';
                    e.currentTarget.style.borderColor = 'rgba(255,255,255,0.05)';
                  }}
                  transition:slide
                >
                  <!-- Icon -->
                  <div class="w-11 h-11 rounded-xl flex items-center justify-center text-xl shrink-0 transition-transform duration-300 group-hover:scale-110 group-hover:rotate-6"
                    style="background: rgba(255,255,255,0.05);">
                    {activity.icon}
                  </div>

                  <!-- Details -->
                  <div class="flex-grow min-w-0">
                    <h4 class="text-white font-semibold text-sm">{activity.category}</h4>
                    <p class="text-slate-600 text-xs mt-0.5">{timeAgo(activity.timestamp)} · {activity.amount}</p>
                  </div>

                  <!-- Impact badge -->
                  <div class="text-right shrink-0">
                    <span class="text-sm font-black text-primary">+{Number(activity.impact).toFixed(2)}</span>
                    <p class="text-[10px] text-slate-600 uppercase tracking-widest font-bold">kg CO₂</p>
                  </div>
                </div>
              {/each}
            </div>
          {/if}
        </GlassCard>
      </div>
    </div>
  {/if}
</div>
