const filter = document.getElementById('ff-enemy-filter');
if (filter) {
    const input = document.getElementById('ff-enemy-search');
    const count = document.getElementById('ff-enemy-count');
    const cards = [...document.querySelectorAll('.ff-enemy-card')];
    const entries = cards.map(card => [card, card.dataset.enemyName.toLowerCase()]);

    function showMatches() {
        const query = input.value.trim().toLowerCase();
        let matches = 0;
        for (const [card, name] of entries) {
            const match = name.includes(query);
            card.toggleAttribute('hidden', !match);
            matches += Number(match);
        }
        count.textContent = matches === 0 ? 'No matching enemies.' : `${matches} of ${cards.length} enemies`;
    }

    function showLinkedEnemy() {
        const target = document.getElementById(window.location.hash.slice(1));
        if (target?.classList.contains('ff-enemy-card') && target.hasAttribute('hidden')) {
            input.value = '';
            showMatches();
            target.scrollIntoView();
        }
    }

    input.addEventListener('input', showMatches);
    window.addEventListener('hashchange', showLinkedEnemy);
    window.addEventListener('pageshow', () => {
        showMatches();
        showLinkedEnemy();
    });
    showMatches();
    showLinkedEnemy();
    filter.removeAttribute('hidden');
}
