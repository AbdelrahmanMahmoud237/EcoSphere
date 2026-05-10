<script lang="ts">
  import { onMount } from 'svelte';
  import { fly, fade, scale } from 'svelte/transition';
  import { quintOut, cubicOut } from 'svelte/easing';
  import GlassCard from '$lib/components/ui/GlassCard.svelte';

  let mounted = $state(false);
  let heroVisible = $state(false);

  // Intersection observer for scroll reveals
  function setupReveal() {
    const observer = new IntersectionObserver(
      (entries) => entries.forEach(e => {
        if (e.isIntersecting) {
          e.target.classList.add('visible');
          observer.unobserve(e.target);
        }
      }),
      { threshold: 0.15 }
    );
    document.querySelectorAll('.reveal').forEach(el => observer.observe(el));
  }

  onMount(() => {
    mounted = true;
    setTimeout(() => { heroVisible = true; }, 80);
    setTimeout(setupReveal, 400);
  });

  const steps = [
    {
      number: '01',
      title: 'Move Green',
      desc: 'Our GPS and motion sensors verify your walking, cycling, or public transport usage. If your speed stays within human-powered limits, you earn rewards automatically.',
      accent: { bg: 'rgba(16,185,129,0.12)', border: 'rgba(16,185,129,0.3)', glow: 'rgba(16,185,129,0.15)', text: '#10b981', label: 'Automated' },
      icon: `<svg xmlns="http://www.w3.org/2000/svg" class="w-9 h-9" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M13 18l5-5-5-5"/><path d="M6 18l5-5-5-5"/></svg>`,
      tag: '🛰️ GPS Verified'
    },
    {
      number: '02',
      title: 'Scan Energy Bills',
      desc: 'Snap a photo of your electricity bill. Our AI agent parses the usage data and verifies your transition to renewable energy or reduced consumption.',
      accent: { bg: 'rgba(6,182,212,0.12)', border: 'rgba(6,182,212,0.3)', glow: 'rgba(6,182,212,0.15)', text: '#06b6d4', label: 'AI Driven' },
      icon: `<svg xmlns="http://www.w3.org/2000/svg" class="w-9 h-9" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z"/><circle cx="12" cy="13" r="4"/></svg>`,
      tag: '🤖 AI Vision'
    },
    {
      number: '03',
      title: 'Trustless Rewards',
      desc: 'Because every action is verified by hardware or AI, your carbon offset tokens are 100% legitimate and tradeable in the EcoSphere marketplace.',
      accent: { bg: 'rgba(234,179,8,0.12)', border: 'rgba(234,179,8,0.3)', glow: 'rgba(234,179,8,0.15)', text: '#eab308', label: 'Secured' },
      icon: `<svg xmlns="http://www.w3.org/2000/svg" class="w-9 h-9" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>`,
      tag: '🛡️ Verified'
    }
  ];
</script>

<div class="relative overflow-x-hidden">

  <!-- Animated particle background -->
  <div class="fixed inset-0 pointer-events-none z-0 overflow-hidden" aria-hidden="true">
    <!-- Large morphing blobs -->
    <div class="absolute top-[-20%] left-[-15%] w-[60%] h-[60%] bg-primary/5 animate-morph blur-[100px]"></div>
    <div class="absolute bottom-[-20%] right-[-10%] w-[50%] h-[50%] bg-secondary/5 animate-morph blur-[100px]" style="animation-delay: -4s;"></div>

    <!-- Orbiting dots -->
    <div class="absolute top-[30%] left-[50%]" style="transform: translate(-50%,-50%);">
      <div class="w-2 h-2 rounded-full bg-primary/40 animate-orbit blur-sm"></div>
      <div class="w-1.5 h-1.5 rounded-full bg-secondary/30 animate-orbit-reverse" style="position:absolute;top:0;left:0;"></div>
    </div>

    <!-- Static glows -->
    <div class="absolute top-[10%] right-[15%] w-72 h-72 rounded-full bg-primary/4 blur-[80px]"></div>
    <div class="absolute top-[60%] left-[5%] w-56 h-56 rounded-full bg-secondary/4 blur-[80px]"></div>
  </div>

  <!-- =========== HERO =========== -->
  <section class="relative z-10 max-w-7xl mx-auto px-6 pt-20 pb-16 lg:pt-32 lg:pb-28 flex flex-col lg:flex-row items-center gap-16 lg:gap-20">

    <!-- LEFT: Copy -->
    <div class="flex-1 text-center lg:text-left" class:translate-y-0={heroVisible} class:opacity-100={heroVisible} class:translate-y-10={!heroVisible} class:opacity-0={!heroVisible} style="transition: all 1s cubic-bezier(0.16,1,0.3,1);">
      <!-- Live badge -->
      <div class="inline-flex items-center gap-2.5 px-4 py-1.5 rounded-full border mb-8"
        style="background: rgba(16,185,129,0.08); border-color: rgba(16,185,129,0.25);">
        <span class="relative flex h-2 w-2">
          <span class="animate-ping absolute inline-flex h-full w-full rounded-full bg-primary opacity-75"></span>
          <span class="relative inline-flex rounded-full h-2 w-2 bg-primary"></span>
        </span>
        <span class="text-primary text-xs font-bold uppercase tracking-[0.12em]">Join the Green Revolution</span>
      </div>

      <h1 class="text-5xl lg:text-[5.5rem] font-black leading-[1.0] mb-6 tracking-tight">
        <span class="text-white block mb-2">Verified Impact,</span>
        <span class="text-gradient-animated block">In Your Pocket.</span>
      </h1>

      <p class="text-lg text-slate-400 mb-10 max-w-xl mx-auto lg:mx-0 leading-relaxed font-light">
        EcoSphere is now a mobile-first platform. Our GPS-verified travel tracking and AI-powered bill analysis ensure your sustainability efforts are accurately rewarded. 
      </p>

      <div class="flex flex-col sm:flex-row items-center justify-center lg:justify-start gap-4 mb-14">
        <button class="btn-primary text-base w-full sm:w-auto text-center px-8 py-4">
          <span>Get the App (iOS/Android)</span>
        </button>
        <a href="#how-it-works" class="btn-ghost text-base w-full sm:w-auto text-center">
          How Verification Works
        </a>
      </div>

      <!-- Social proof micro-stats -->
      <div class="flex items-center justify-center lg:justify-start gap-8">
        <div class="flex flex-col items-center lg:items-start">
          <span class="text-2xl font-black text-white stat-number tracking-tight">12.4k+</span>
          <span class="text-[11px] text-slate-500 uppercase tracking-[0.12em] mt-0.5">Eco Warriors</span>
        </div>
        <div class="w-px h-10 bg-white/8"></div>
        <div class="flex flex-col items-center lg:items-start">
          <span class="text-2xl font-black text-white stat-number tracking-tight">450t</span>
          <span class="text-[11px] text-slate-500 uppercase tracking-[0.12em] mt-0.5">CO₂ Offset</span>
        </div>
        <div class="w-px h-10 bg-white/8"></div>
        <div class="flex flex-col items-center lg:items-start">
          <span class="text-2xl font-black text-white stat-number tracking-tight">98%</span>
          <span class="text-[11px] text-slate-500 uppercase tracking-[0.12em] mt-0.5">Satisfaction</span>
        </div>
      </div>
    </div>

    <!-- RIGHT: Animated image composition -->
    <div class="flex-1 relative"
      class:scale-100={heroVisible} class:opacity-100={heroVisible}
      class:scale-90={!heroVisible} class:opacity-0={!heroVisible}
      style="transition: all 1.1s cubic-bezier(0.16,1,0.3,1) 0.2s;">

      <!-- Glowing ring behind image -->
      <div class="absolute inset-0 flex items-center justify-center pointer-events-none">
        <div class="w-80 h-80 rounded-full border border-primary/10 animate-pulse-glow"></div>
        <div class="absolute w-64 h-64 rounded-full border border-secondary/10" style="animation: pulse-glow 3.5s ease-in-out infinite 1s;"></div>
      </div>

      <div class="relative z-10 animate-float">
        <!-- Main image card -->
        <div class="glass-card p-2 shadow-2xl"
          style="box-shadow: 0 40px 80px rgba(0,0,0,0.5), 0 0 60px rgba(16,185,129,0.1);">
          <!-- Scan line animation -->
          <div class="relative overflow-hidden rounded-[1.25rem]">
            <img
              src="https://images.unsplash.com/photo-1542601906990-b4d3fb778b09?auto=format&fit=crop&q=80&w=800"
              alt="Sustainable nature"
              class="w-full rounded-[1.25rem] object-cover"
              style="filter: saturate(1.1) brightness(0.92);"
            />
            <!-- Scanning line overlay -->
            <div class="absolute inset-0 overflow-hidden rounded-[1.25rem] pointer-events-none">
              <div class="animate-scan absolute left-0 right-0 h-[2px]"
                style="background: linear-gradient(90deg, transparent, rgba(16,185,129,0.6), transparent);"></div>
            </div>
            <!-- Bottom gradient overlay -->
            <div class="absolute inset-x-0 bottom-0 h-24 rounded-b-[1.25rem]"
              style="background: linear-gradient(to top, rgba(6,13,26,0.7), transparent);"></div>
          </div>
          <!-- Shimmer overlay -->
          <div class="absolute inset-0 rounded-[1.5rem] animate-shimmer pointer-events-none"></div>
        </div>

        <!-- Floating stat: Latest action — top right -->
        <div class="absolute -top-5 -right-4 lg:-right-10 glass p-3.5 rounded-2xl shadow-2xl animate-float"
          style="animation-delay: 1.2s; box-shadow: 0 10px 40px rgba(0,0,0,0.4);">
          <div class="flex items-center gap-3">
            <div class="w-9 h-9 rounded-xl flex items-center justify-center text-primary animate-pulse-glow shrink-0"
              style="background: rgba(16,185,129,0.15);">
              <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 2v20M2 12h20"/></svg>
            </div>
            <div>
              <p class="text-[9px] text-slate-500 uppercase font-bold tracking-widest">Latest Action</p>
              <p class="text-sm font-bold text-white leading-tight">Recycled 5kg Plastic</p>
              <p class="text-[10px] text-primary font-semibold">+2.5kg CO₂ saved</p>
            </div>
          </div>
        </div>

        <!-- Floating stat: Community goal — bottom left -->
        <div class="absolute -bottom-5 -left-4 lg:-left-10 glass p-3.5 rounded-2xl shadow-2xl animate-float"
          style="animation-delay: 2.4s; box-shadow: 0 10px 40px rgba(0,0,0,0.4);">
          <div class="flex items-center gap-3">
            <div class="w-9 h-9 rounded-xl flex items-center justify-center text-secondary shrink-0"
              style="background: rgba(6,182,212,0.15);">
              <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><path d="M12 8v4l3 3"/></svg>
            </div>
            <div>
              <p class="text-[9px] text-slate-500 uppercase font-bold tracking-widest">Community Goal</p>
              <p class="text-sm font-bold text-white leading-tight">May Climate Sprint</p>
              <!-- Progress bar -->
              <div class="mt-1.5 w-28 h-1.5 rounded-full bg-white/10 overflow-hidden">
                <div class="h-full rounded-full bg-secondary" style="width: 72%; transition: width 1s ease;"></div>
              </div>
              <p class="text-[10px] text-secondary font-semibold mt-1">72% complete</p>
            </div>
          </div>
        </div>

        <!-- Floating mini badge — top left -->
        <div class="absolute top-4 left-4 animate-float" style="animation-delay: 0.8s;">
          <div class="glass px-3 py-2 rounded-xl flex items-center gap-2"
            style="border-color: rgba(16,185,129,0.3);">
            <span class="text-base">🌱</span>
            <span class="text-xs font-bold text-primary">Eco Level 12</span>
          </div>
        </div>
      </div>
    </div>
  </section>

  <!-- Divider with animated glow -->
  <div class="relative z-10 max-w-7xl mx-auto px-6">
    <div class="h-px w-full"
      style="background: linear-gradient(90deg, transparent, rgba(16,185,129,0.3), rgba(6,182,212,0.3), transparent);"></div>
  </div>

  <!-- =========== HOW IT WORKS =========== -->
  <section id="how-it-works" class="relative z-10 max-w-7xl mx-auto px-6 py-28">

    <div class="text-center mb-20 reveal">
      <div class="inline-flex items-center gap-2 px-4 py-1.5 rounded-full mb-5"
        style="background: rgba(6,182,212,0.08); border: 1px solid rgba(6,182,212,0.2);">
        <span class="w-1.5 h-1.5 rounded-full bg-secondary inline-block"></span>
        <span class="text-secondary text-xs font-bold uppercase tracking-widest">Three Simple Steps</span>
      </div>
      <h2 class="text-4xl lg:text-6xl font-black text-white mb-5 leading-tight tracking-tight">How EcoSphere Works</h2>
      <p class="text-slate-400 max-w-2xl mx-auto text-lg leading-relaxed font-light">
        From logging your first deed to topping the global leaderboard — here's how the platform turns everyday choices into collective change.
      </p>
    </div>

    <!-- Step cards -->
    <div class="grid grid-cols-1 md:grid-cols-3 gap-6 lg:gap-8 relative">

      <!-- Animated connector line (desktop) -->
      <div class="hidden md:flex absolute top-[5.5rem] left-[calc(33%+2rem)] right-[calc(33%+2rem)] items-center pointer-events-none" aria-hidden="true">
        <div class="flex-1 h-px" style="background: linear-gradient(90deg, {steps[0].accent.text}40, {steps[1].accent.text}40);"></div>
        <div class="w-2 h-2 rounded-full mx-1 animate-pulse" style="background: {steps[1].accent.text};"></div>
        <div class="flex-1 h-px" style="background: linear-gradient(90deg, {steps[1].accent.text}40, {steps[2].accent.text}40);"></div>
      </div>

      {#each steps as step, i}
        <div class="reveal group relative" style="transition-delay: {i * 150}ms;">
          <div
            class="relative h-full rounded-2xl p-7 flex flex-col transition-all duration-500 group-hover:-translate-y-3 overflow-hidden"
            style="
              background: linear-gradient(145deg, rgba(17,24,39,0.9) 0%, rgba(15,31,53,0.95) 100%);
              border: 1px solid {step.accent.border};
              box-shadow: 0 0 0 0 transparent;
            "
            onmouseenter={e => {
              e.currentTarget.style.boxShadow = `0 24px 60px rgba(0,0,0,0.5), 0 0 50px ${step.accent.glow}`;
            }}
            onmouseleave={e => {
              e.currentTarget.style.boxShadow = '0 0 0 0 transparent';
            }}
          >
            <!-- Corner glow -->
            <div class="absolute top-0 right-0 w-40 h-40 rounded-full pointer-events-none opacity-20 blur-2xl"
              style="background: radial-gradient(circle, {step.accent.text}, transparent); transform: translate(30%, -30%);"></div>

            <!-- Top row: number + tag -->
            <div class="flex items-center justify-between mb-6">
              <!-- Bold visible step number -->
              <div class="flex items-center justify-center w-12 h-12 rounded-2xl font-black text-lg"
                style="background: {step.accent.bg}; color: {step.accent.text}; border: 1px solid {step.accent.border};">
                {step.number}
              </div>
              <!-- Category tag -->
              <span class="text-[10px] font-bold uppercase tracking-wider px-2.5 py-1 rounded-full"
                style="background: {step.accent.bg}; color: {step.accent.text};">{step.tag}</span>
            </div>

            <!-- Icon -->
            <div class="w-16 h-16 rounded-2xl flex items-center justify-center mb-6 transition-all duration-500 group-hover:scale-110"
              style="background: {step.accent.bg}; color: {step.accent.text};">
              {@html step.icon}
            </div>

            <!-- Text -->
            <h3 class="text-xl font-bold text-white mb-3">{step.title}</h3>
            <p class="text-slate-400 leading-relaxed text-sm font-light flex-grow">{step.desc}</p>

            <!-- Bottom accent line -->
            <div class="mt-6 h-0.5 w-full rounded-full" style="background: linear-gradient(90deg, {step.accent.text}80, transparent);"></div>
          </div>
        </div>
      {/each}
    </div>
  </section>

  <!-- =========== CTA SECTION =========== -->
  <section class="relative z-10 max-w-7xl mx-auto px-6 pb-24">
    <div class="reveal glass-card p-12 lg:p-16 text-center relative overflow-hidden"
      style="border-color: rgba(16,185,129,0.15);">
      <!-- Animated gradient background -->
      <div class="absolute inset-0 pointer-events-none"
        style="background: radial-gradient(ellipse 80% 60% at 50% 50%, rgba(16,185,129,0.06) 0%, transparent 70%);"></div>
      <!-- Orbiting decorative dots -->
      <div class="absolute top-6 right-8 w-2 h-2 rounded-full bg-primary/40 animate-float" style="animation-delay:0s;"></div>
      <div class="absolute bottom-8 left-10 w-1.5 h-1.5 rounded-full bg-secondary/40 animate-float" style="animation-delay:1.5s;"></div>
      <div class="absolute top-12 left-16 w-1 h-1 rounded-full bg-primary/30 animate-float" style="animation-delay:0.8s;"></div>

      <div class="relative z-10">
        <span class="inline-block text-4xl mb-6 animate-float">🌍</span>
        <h2 class="text-4xl lg:text-5xl font-black text-white mb-5 leading-tight">
          Ready to Make an <span class="text-gradient">Impact?</span>
        </h2>
        <p class="text-slate-400 max-w-xl mx-auto mb-10 text-lg font-light leading-relaxed">
          Join over 12,000 eco warriors already transforming their daily habits into a measurable global movement.
        </p>
        <button class="btn-primary text-base px-10 py-4 inline-block">
          <span>Get the App Now →</span>
        </button>
      </div>
    </div>
  </section>

</div>
