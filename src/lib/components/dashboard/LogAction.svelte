<script lang="ts">
  import GlassCard from '../ui/GlassCard.svelte';
  
  let { onActionLogged } = $props();
  
  let selectedCategory = $state('transport');
  let amount = $state(0);
  let submitting = $state(false);
  
  const categories = [
    { id: 'transport', label: 'Transport', icon: '🚗', factor: 0.2, unit: 'km', desc: 'Bike/walk instead of driving' },
    { id: 'waste', label: 'Recycle', icon: '♻️', factor: 0.5, unit: 'kg', desc: 'Recycled materials' },
    { id: 'diet', label: 'Plant-based', icon: '🥗', factor: 0.8, unit: 'meals', desc: 'Meat-free meals' },
    { id: 'energy', label: 'Energy', icon: '💡', factor: 0.1, unit: 'kWh', desc: 'Reduced electricity' }
  ];

  let selectedCat = $derived(categories.find(c => c.id === selectedCategory));
  let estimatedImpact = $derived(amount > 0 ? (amount * (selectedCat?.factor || 0)).toFixed(2) : '0.00');

  async function handleSubmit() {
    if (amount <= 0 || submitting) return;
    submitting = true;
    
    await onActionLogged({
      category: selectedCategory,
      amount,
      impact: amount * (selectedCat?.factor || 0),
      unit: selectedCat?.unit,
      timestamp: new Date()
    });
    
    amount = 0;
    submitting = false;
  }
</script>

<GlassCard class="w-full">
  <div class="flex items-center justify-between mb-6">
    <h3 class="text-lg font-bold text-white">Log a Green Deed</h3>
    <span class="text-2xl animate-float" style="animation-delay:0.5s;">🌿</span>
  </div>

  <!-- Category grid -->
  <div class="grid grid-cols-2 gap-2.5 mb-6">
    {#each categories as cat}
      <button 
        class="flex flex-col items-center gap-1.5 p-3.5 rounded-xl border text-left transition-all duration-300 group"
        style="{selectedCategory === cat.id
          ? 'background: rgba(16,185,129,0.12); border-color: rgba(16,185,129,0.4); box-shadow: 0 0 20px rgba(16,185,129,0.08);'
          : 'background: rgba(255,255,255,0.03); border-color: rgba(255,255,255,0.06);'}"
        onclick={() => selectedCategory = cat.id}
      >
        <span class="text-xl transition-transform duration-300 group-hover:scale-110">{cat.icon}</span>
        <span class="text-xs font-bold {selectedCategory === cat.id ? 'text-primary' : 'text-slate-400'}">{cat.label}</span>
        <span class="text-[10px] text-slate-600 text-center leading-tight">{cat.desc}</span>
      </button>
    {/each}
  </div>

  <!-- Amount input -->
  <div class="mb-5">
    <label for="amount" class="block text-xs text-slate-500 uppercase tracking-widest font-semibold mb-2">
      Amount in {selectedCat?.unit}
    </label>
    <div class="relative">
      <input 
        id="amount"
        type="number"
        min="0"
        bind:value={amount}
        placeholder="Enter amount..."
        class="w-full rounded-xl px-4 py-3.5 text-white text-sm font-medium placeholder:text-slate-600 outline-none transition-all duration-300"
        style="background: rgba(255,255,255,0.04); border: 1px solid rgba(255,255,255,0.08);"
        onfocus={e => e.currentTarget.style.borderColor = 'rgba(16,185,129,0.5)'}
        onblur={e => e.currentTarget.style.borderColor = 'rgba(255,255,255,0.08)'}
      />
      <span class="absolute right-4 top-1/2 -translate-y-1/2 text-xs text-slate-500 font-semibold">
        {selectedCat?.unit}
      </span>
    </div>
  </div>

  <!-- Impact preview -->
  {#if amount > 0}
    <div class="mb-5 flex items-center justify-between p-3 rounded-xl"
      style="background: rgba(16,185,129,0.06); border: 1px solid rgba(16,185,129,0.15);">
      <span class="text-xs text-slate-400 font-medium">Estimated CO₂ offset</span>
      <span class="text-sm font-black text-primary">~{estimatedImpact} kg</span>
    </div>
  {/if}

  <button 
    class="btn-primary w-full py-3.5 flex items-center justify-center gap-2 disabled:opacity-40 disabled:cursor-not-allowed"
    onclick={handleSubmit}
    disabled={amount <= 0 || submitting}
  >
    {#if submitting}
      <span class="w-4 h-4 border-2 border-white border-t-transparent rounded-full animate-spin"></span>
      <span>Logging...</span>
    {:else}
      <span>Submit Green Deed ✓</span>
    {/if}
  </button>
</GlassCard>
