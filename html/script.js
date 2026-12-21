const panel = document.getElementById('panel');
const labelSection = document.getElementById('labelSection');
const collectionSection = document.getElementById('collectionSection');
const list = document.getElementById('list');
const countSpan = document.getElementById('count');
const startBtn = document.getElementById('startBtn');
const cancelBtn = document.getElementById('cancelBtn');
const labelInput = document.getElementById('sessionLabel');

let mouseMode = false;
let labelOpen = false;

function post(name, body) {
    return fetch(`https://${GetParentResourceName()}/${name}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body || {})
    }).catch(err => console.error(name + ' failed:', err));
}

// Handle messages from Lua
window.addEventListener('message', (e) => {
    const d = e.data;

    if (d.action === 'show') {
        panel.classList.remove('hidden');
        labelSection.style.display = 'block';
        collectionSection.style.display = 'none';
        labelInput.value = ''; // Clear input
        labelInput.focus();
        labelOpen = true;
    } 
    else if (d.action === 'hide') {
        labelOpen = false;
        mouseMode = false;
        panel.classList.remove('mouse');
        panel.classList.add('hidden');
        list.innerHTML = '';
        countSpan.textContent = '0';
        labelSection.style.display = 'block';
        collectionSection.style.display = 'none';
    } 
    else if (d.action === 'startCollection') {
        labelOpen = false;
        labelSection.style.display = 'none';
        collectionSection.style.display = 'block';
    } 
    else if (d.action === 'add') {
        const item = document.createElement('div');
        item.className = 'coord-item';
        item.dataset.index = d.index;  // ← Crucial for highlighting
        item.innerHTML = `
            ${d.text}
            <button class="delete-btn" onclick="deleteCoord(${d.index})">X</button>
        `;
        list.appendChild(item);
        countSpan.textContent = list.children.length;
        list.scrollTop = list.scrollHeight;
    } 
    else if (d.action === 'mouse') {
        mouseMode = !!d.state;
        panel.classList.toggle('mouse', mouseMode);
    }
    else if (d.action === 'clear') {
        list.innerHTML = '';
        countSpan.textContent = '0';
    } 
    else if (d.action === 'highlight') {
        // Remove highlight from all items
        document.querySelectorAll('.coord-item').forEach(item => {
            item.classList.remove('highlighted');
        });
        // Highlight the selected one
        const selected = document.querySelector(`.coord-item[data-index="${d.index}"]`);
        if (selected) {
            selected.classList.add('highlighted');
            selected.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
        }
    } 
    else if (d.action === 'delete') {
        const item = document.querySelector(`.coord-item[data-index="${d.index}"]`);
        if (item) {
            item.remove();
            countSpan.textContent = list.children.length;
        }
    }
});

// Start session
function startSession() {
    const label = labelInput.value.trim() || "Unnamed";
    fetch(`https://${GetParentResourceName()}/submitLabel`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ label })
    }).catch(err => console.error('Submit label failed:', err));
}

// Cancel session
function cancelSession() {
    fetch(`https://${GetParentResourceName()}/cancel`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    }).catch(err => console.error('Cancel failed:', err));
}

// Delete coord (via button click)
function deleteCoord(index) {
    fetch(`https://${GetParentResourceName()}/delete`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ index })
    }).catch(err => console.error('Delete failed:', err));
}

startBtn.addEventListener('click', startSession);
labelInput.addEventListener('keypress', (e) => {
    if (e.key === 'Enter') startSession();
});
cancelBtn.addEventListener('click', cancelSession);

// While the cursor is showing, ALT or ESC hands control back to the game.
// While the label box is open, ESC cancels.
document.addEventListener('keydown', (e) => {
    if (mouseMode && (e.key === 'Alt' || e.key === 'Escape')) {
        e.preventDefault();
        post('mouseOff');
    } else if (labelOpen && e.key === 'Escape') {
        cancelSession();
    }
});
