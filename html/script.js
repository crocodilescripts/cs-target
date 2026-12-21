const root = document.getElementById('root')
const box = document.getElementById('options')
const post = (name, data = {}) => fetch(`https://${GetParentResourceName()}/${name}`, { method: 'POST', body: JSON.stringify(data) })

const rgba = (hex, a) => {
    const n = parseInt(hex.slice(1), 16)
    return `rgba(${n >> 16}, ${(n >> 8) & 255}, ${n & 255}, ${a})`
}

function paint(t) {
    const set = (name, value) => root.style.setProperty(name, value)
    set('--teal', t.Color)
    set('--glow', rgba(t.Color, .55))
    set('--ink', rgba(t.Background, .86))
    set('--on', t.Background)
    set('--text', t.TextColor)
    set('--eye', `${t.EyeSize}vh`)
    set('--size', `${t.TextSize}vh`)
}

window.addEventListener('message', ({ data }) => {
    if (data.action === 'open') {
        root.hidden = false
        root.className = ''
        paint(data.theme)
        box.replaceChildren()
        for (const id of ['hold', 'cursor', 'close']) document.getElementById(id).textContent = data.text[id]
    } else if (data.action === 'focus') {
        root.classList.add('focus')
    } else if (data.action === 'close') {
        root.hidden = true
    } else if (data.action === 'options') {
        root.classList.toggle('found', data.options.length > 0)
        box.replaceChildren(...data.options.map((option, i) => {
            const button = document.createElement('button')
            button.style.animationDelay = `${i * 45}ms`
            const part = (tag, className, text = '') => {
                const node = document.createElement(tag)
                node.className = className
                node.textContent = text
                return node
            }
            const icon = part('span', 'icon')
            icon.append(part('i', option.icon || 'fas fa-hand-pointer'))
            button.append(icon, part('span', 'label', option.label))
            button.onclick = () => post('select', { index: i + 1 })
            return button
        }))
    }
})

window.addEventListener('keydown', e => {
    if (e.key === 'Escape') post('close')
})

window.addEventListener('contextmenu', e => {
    e.preventDefault()
})

window.addEventListener('mousedown', e => {
    if (e.button === 2 && root.classList.contains('focus')) post('close')
})
