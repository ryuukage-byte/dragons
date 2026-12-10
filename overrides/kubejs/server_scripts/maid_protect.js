// Player (termasuk panah/proyektil dari player) tidak bisa melukai maid Touhou Little Maid.
// Mob lain tetap bisa melukai maid seperti biasa.
EntityEvents.beforeHurt('touhou_little_maid:maid', event => {
  const attacker = event.source.entity
  if (attacker && attacker.isPlayer()) {
    event.setDamage(0)
  }
})
