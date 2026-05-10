<script lang="ts">
  import '../app.css';
  import Navbar from '$lib/components/Navbar.svelte';
  import Footer from '$lib/components/Footer.svelte';
  import { onMount } from 'svelte';

  let { children } = $props();

  // Simple reveal animation on mount
  let mounted = $state(false);
  onMount(() => {
    mounted = true;
  });
</script>

<div class="min-h-screen flex flex-col transition-opacity duration-700 {mounted ? 'opacity-100' : 'opacity-0'}">
  <Navbar />
  
  <main class="flex-grow pt-24">
    {@render children()}
  </main>

  <Footer />
</div>

<style>
  :global(html) {
    scroll-behavior: smooth;
  }
</style>
