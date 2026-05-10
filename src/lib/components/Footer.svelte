<footer class="relative z-10 mt-20 border-t" style="border-color: rgba(255,255,255,0.04);">
  <div class="max-w-7xl mx-auto px-6 py-14 grid grid-cols-1 md:grid-cols-4 gap-10">
    <!-- Brand -->
    <div class="col-span-1 md:col-span-2">
      <div class="flex items-center gap-2.5 mb-4">
        <div class="w-8 h-8 rounded-xl flex items-center justify-center shrink-0"
          style="background: linear-gradient(135deg, #10b981, #059669);">
          <svg xmlns="http://www.w3.org/2000/svg" class="w-4 h-4 text-white" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
            <path d="M12 2a10 10 0 0 1 10 10c0 5.523-4.477 10-10 10S2 17.523 2 12A10 10 0 0 1 12 2z"/>
            <path d="M7 12a5 5 0 0 1 5-5"/>
            <path d="M12 17a5 5 0 0 0 5-5"/>
          </svg>
        </div>
        <span class="text-base font-black text-white">Eco<span class="text-gradient">Sphere</span></span>
      </div>
      <p class="text-slate-500 text-sm leading-relaxed max-w-xs font-light">
        Empowering communities to take collective action for a sustainable future. Every small deed counts.
      </p>
    </div>

    <div>
      <h4 class="text-white font-bold text-sm mb-4 uppercase tracking-widest">Platform</h4>
      <ul class="space-y-3">
        <li><a href="/" class="text-slate-500 text-sm hover:text-primary transition-colors duration-200 font-light">Home</a></li>
        <li><a href="/dashboard" class="text-slate-500 text-sm hover:text-primary transition-colors duration-200 font-light">Dashboard</a></li>
        <li><a href="/leaderboard" class="text-slate-500 text-sm hover:text-primary transition-colors duration-200 font-light">Leaderboard</a></li>
        <li><a href="/#how-it-works" class="text-slate-500 text-sm hover:text-primary transition-colors duration-200 font-light">How it Works</a></li>
      </ul>
    </div>

    <div>
      <h4 class="text-white font-bold text-sm mb-4 uppercase tracking-widest">Built With</h4>
      <ul class="space-y-3">
        {#each ['Svelte 5', 'Tailwind CSS v4', 'SvelteKit API', 'Local Persistence'] as tech}
          <li class="text-slate-500 text-sm font-light flex items-center gap-2">
            <span class="w-1 h-1 rounded-full bg-primary/50 shrink-0"></span>
            {tech}
          </li>
        {/each}
      </ul>
    </div>
  </div>

  <div class="max-w-7xl mx-auto px-6 pb-8 flex flex-col md:flex-row items-center justify-between gap-4"
    style="border-top: 1px solid rgba(255,255,255,0.04); padding-top: 2rem;">
    <p class="text-slate-600 text-xs">
      &copy; 2026 EcoSphere · Built for <span class="text-primary">Coolest Projects</span>
    </p>
    <p class="text-slate-700 text-xs">Svelte 5 + Tailwind CSS v4</p>
  </div>
</footer>
