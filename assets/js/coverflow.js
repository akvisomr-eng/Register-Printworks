/* Original, dependency-free coverflow behavior for Register Printworks. */
(function () {
  'use strict';

  var root = document.querySelector('body.coverflow-page');
  if (!root) return;

  var container = document.querySelector('.coverflow-container');
  var gallery = document.getElementById('rp-coverflow');
  if (!container || !gallery) return;
  var items = Array.prototype.slice.call(gallery.querySelectorAll('.coverflow-item'));
  var title = document.getElementById('rp-current-title');
  var description = document.getElementById('rp-current-description');
  var dotsContainer = document.getElementById('rp-dots');
  var counter = document.getElementById('rp-slide-counter');
  var playButton = document.getElementById('rp-playPause');
  var slideCta = document.getElementById('rp-slide-cta');
  var menuToggle = document.getElementById('rp-menuToggle');
  var mainMenu = document.getElementById('mainMenu');
  var currentIndex = 0;
  var isAnimating = false;
  var isPlaying = true;
  var autoplayTimer = null;
  var reduceMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  if (!items.length || !container || !gallery) return;

  items.forEach(function (item, index) {
    var dot = document.createElement('button');
    dot.type = 'button';
    dot.className = 'coverflow-dot';
    dot.setAttribute('aria-label', 'Tampilkan slide ' + (index + 1) + ': ' + (item.dataset.title || ''));
    dot.addEventListener('click', function () { goTo(index); });
    dotsContainer.appendChild(dot);
  });
  var dots = Array.prototype.slice.call(dotsContainer.children);

  function update() {
    var step = window.innerWidth < 560 ? 102 : (window.innerWidth < 900 ? 148 : 198);
    items.forEach(function (item, index) {
      var offset = index - currentIndex;
      if (offset > items.length / 2) offset -= items.length;
      if (offset < -items.length / 2) offset += items.length;
      var distance = Math.abs(offset);
      var direction = Math.sign(offset);
      var x = offset * step;
      var z = -distance * 145;
      var rotation = -direction * Math.min(distance * 48, 58);
      var scale = 1 - distance * .075;
      var opacity = distance > 3 ? 0 : 1 - distance * .17;
      item.style.transform = 'translateX(' + x + 'px) translateZ(' + z + 'px) rotateY(' + rotation + 'deg) scale(' + scale + ')';
      item.style.opacity = opacity;
      item.style.zIndex = String(100 - distance);
      item.classList.toggle('active', index === currentIndex);
      item.setAttribute('aria-hidden', index === currentIndex ? 'false' : 'true');
    });

    dots.forEach(function (dot, index) {
      dot.classList.toggle('active', index === currentIndex);
      dot.setAttribute('aria-current', index === currentIndex ? 'true' : 'false');
    });

    var current = items[currentIndex];
    title.textContent = current.dataset.title || '';
    description.textContent = current.dataset.description || '';
    counter.textContent = String(currentIndex + 1).padStart(2, '0') + ' / ' + String(items.length).padStart(2, '0');
    if (slideCta) {
      slideCta.dataset.product = current.dataset.product || 'Lainnya';
      slideCta.setAttribute('aria-label', 'Konsultasi ' + (current.dataset.title || 'produk cetak'));
    }

    title.style.animation = 'none';
    description.style.animation = 'none';
    window.requestAnimationFrame(function () {
      title.style.animation = '';
      description.style.animation = '';
    });
  }

  function goTo(index) {
    if (isAnimating) return;
    currentIndex = (index + items.length) % items.length;
    isAnimating = true;
    update();
    window.setTimeout(function () { isAnimating = false; }, reduceMotion ? 0 : 620);
  }

  function navigate(direction) { goTo(currentIndex + direction); }

  function stopAutoplay() {
    if (autoplayTimer) window.clearInterval(autoplayTimer);
    autoplayTimer = null;
  }

  function startAutoplay() {
    stopAutoplay();
    if (reduceMotion || !isPlaying) return;
    autoplayTimer = window.setInterval(function () { navigate(1); }, 4500);
  }

  function updatePlayButton() {
    if (!playButton) return;
    playButton.textContent = isPlaying && !reduceMotion ? '❚❚' : '▶';
    playButton.setAttribute('aria-label', isPlaying && !reduceMotion ? 'Jeda autoplay galeri' : 'Putar autoplay galeri');
    playButton.setAttribute('aria-pressed', String(isPlaying && !reduceMotion));
  }

  if (playButton) {
    playButton.addEventListener('click', function () {
      isPlaying = !isPlaying;
      updatePlayButton();
      if (isPlaying) startAutoplay(); else stopAutoplay();
    });
  }

  document.querySelectorAll('.coverflow-nav').forEach(function (button) {
    button.addEventListener('click', function () { navigate(button.classList.contains('prev') ? -1 : 1); });
  });

  items.forEach(function (item, index) {
    item.addEventListener('click', function () { goTo(index); });
  });

  container.addEventListener('keydown', function (event) {
    if (event.key === 'ArrowLeft') { event.preventDefault(); navigate(-1); }
    if (event.key === 'ArrowRight') { event.preventDefault(); navigate(1); }
    if (event.key === 'Home') { event.preventDefault(); goTo(0); }
    if (event.key === 'End') { event.preventDefault(); goTo(items.length - 1); }
  });

  var touchStartX = 0;
  var touchStartY = 0;
  var trackingTouch = false;
  container.addEventListener('touchstart', function (event) {
    touchStartX = event.changedTouches[0].clientX;
    touchStartY = event.changedTouches[0].clientY;
    trackingTouch = true;
  }, { passive: true });
  container.addEventListener('touchend', function (event) {
    if (!trackingTouch) return;
    trackingTouch = false;
    var diffX = touchStartX - event.changedTouches[0].clientX;
    var diffY = touchStartY - event.changedTouches[0].clientY;
    if (Math.abs(diffX) > 35 && Math.abs(diffX) > Math.abs(diffY)) navigate(diffX > 0 ? 1 : -1);
  }, { passive: true });

  window.addEventListener('resize', update);
  document.addEventListener('visibilitychange', function () {
    if (document.hidden) stopAutoplay(); else startAutoplay();
  });

  if (menuToggle && mainMenu) {
    menuToggle.addEventListener('click', function (event) {
      event.stopPropagation();
      var open = mainMenu.classList.toggle('open');
      menuToggle.setAttribute('aria-expanded', String(open));
      menuToggle.textContent = open ? '×' : '☰';
    });
    mainMenu.querySelectorAll('a').forEach(function (link) {
      link.addEventListener('click', function () {
        mainMenu.classList.remove('open');
        menuToggle.setAttribute('aria-expanded', 'false');
        menuToggle.textContent = '☰';
      });
    });
    document.addEventListener('click', function (event) {
      if (!mainMenu.contains(event.target) && !menuToggle.contains(event.target)) {
        mainMenu.classList.remove('open');
        menuToggle.setAttribute('aria-expanded', 'false');
        menuToggle.textContent = '☰';
      }
    });
  }

  if (reduceMotion) isPlaying = false;
  updatePlayButton();
  update();
  startAutoplay();
})();
