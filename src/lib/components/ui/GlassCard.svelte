<script lang="ts">
  let { children, class: className = "" } = $props();
</script>

<div class="glass-card glass-hover p-6 {className}">
  {@render children()}
</div>
