<script lang="ts">
  import { page } from '$app/stores';
  import { onMount } from 'svelte';

  let scrolled = $state(false);

  const navLinks = [
    { href: '/', label: 'Home' },
    { href: '#how-it-works', label: 'How it Works' }
  ];

  onMount(() => {
    const handleScroll = () => { scrolled = window.scrollY > 20; };
    window.addEventListener('scroll', handleScroll, { passive: true });
    return () => window.removeEventListener('scroll', handleScroll);
  });
</script>

<nav class="fixed top-0 left-0 right-0 z-50 px-4 py-4 transition-all duration-500">
  <div class="max-w-7xl mx-auto flex items-center justify-between px-5 py-3 rounded-2xl transition-all duration-500"
    style="{scrolled
      ? 'background: rgba(6,13,26,0.85); backdrop-filter: blur(24px); -webkit-backdrop-filter: blur(24px); border: 1px solid rgba(255,255,255,0.07); box-shadow: 0 8px 40px rgba(0,0,0,0.4);'
      : 'background: transparent; border: 1px solid transparent;'}">

    <!-- Logo -->
    <a href="/" class="flex items-center gap-2.5 group">
      <div class="w-9 h-9 rounded-xl flex items-center justify-center transition-all duration-300 group-hover:scale-110 group-hover:rotate-6"
        style="background: linear-gradient(135deg, #10b981, #059669); box-shadow: 0 4px 14px rgba(16,185,129,0.3);">
        <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5 text-white" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
          <path d="M12 2a10 10 0 0 1 10 10c0 5.523-4.477 10-10 10S2 17.523 2 12A10 10 0 0 1 12 2z"/>
          <path d="M7 12a5 5 0 0 1 5-5"/>
          <path d="M12 17a5 5 0 0 0 5-5"/>
        </svg>
      </div>
      <span class="text-lg font-black tracking-tight text-white">Eco<span class="text-gradient">Sphere</span></span>
    </a>

    <!-- Nav links -->
    <div class="hidden md:flex items-center gap-1">
      {#each navLinks as link}
        <a
          href={link.href}
          class="px-4 py-2 text-sm font-medium rounded-xl transition-all duration-300"
          style="{$page.url.pathname === link.href
            ? 'color: #10b981; background: rgba(16,185,129,0.1);'
            : 'color: rgba(148,163,184,0.9);'}"
        >
          {link.label}
        </a>
      {/each}
    </div>

    <!-- CTA -->
    <button class="btn-primary text-sm px-5 py-2.5">
      <span>Get the App</span>
    </button>
  </div>
</nav>
