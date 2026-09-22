const MOBILE_BREAKPOINT = 768;
const isMobile = window.innerWidth <= MOBILE_BREAKPOINT;

const templateId = isMobile ? 'mobile-template' : 'desktop-template';
const template = document.getElementById(templateId);
const mount = document.getElementById('app-mount');
mount.appendChild(template.content.cloneNode(true));

if (isMobile) {
  document.body.classList.add('mobile-home-body');
  import('./mobile-home.js');
} else {
  import('../script.js');
}

// Quando o usuário redimensiona a janela (ex.: abrindo DevTools ou girando a tela)
// cruzando o breakpoint de 768px, recarrega para montar o template correto.
let lastIsMobile = isMobile;
let resizeTimeout = null;
window.addEventListener('resize', () => {
  clearTimeout(resizeTimeout);
  resizeTimeout = setTimeout(() => {
    const currentIsMobile = window.innerWidth <= MOBILE_BREAKPOINT;
    if (currentIsMobile !== lastIsMobile) {
      window.location.reload();
    }
  }, 150);
});

