do ($ = jQuery) ->
  COOKIE_NAME = 'cookie_consent'
  METRIKA_ID = 44847067

  getCookie = (name) ->
    escapedName = name.replace(/([\.$?*|{}\(\)\[\]\\\/\+^])/g, '\\$1')
    matches = document.cookie.match(new RegExp("(?:^|; )#{escapedName}=([^;]*)"))
    if matches then decodeURIComponent(matches[1]) else undefined

  setCookie = (name, value, days) ->
    date = new Date()
    date.setTime(date.getTime() + (days * 24 * 60 * 60 * 1000))
    expires = "; expires=#{date.toUTCString()}"
    secure = if location.protocol is 'https:' then '; Secure' else ''
    document.cookie = "#{name}=#{encodeURIComponent(value)}#{expires}; path=/; SameSite=Lax#{secure}"

  initYandexMetrika = ->
    unless window.yaCounterInitialized
      window.yaCounterInitialized = true
      metrikaUrl = 'https://' + 'mc.yandex.ru' + '/metrika/tag.js'

      ((m, e, t, r, i, k, a) ->
        m[i] = m[i] or -> (m[i].a = m[i].a or []).push(arguments)
        m[i].l = 1 * new Date()
        for script in document.scripts
          return if script.src is r
        k = e.createElement(t)
        a = e.getElementsByTagName(t)[0]
        k.async = 1
        k.src = r
        a.parentNode.insertBefore(k, a)
      )(window, document, 'script', metrikaUrl, 'ym')

      window.ym METRIKA_ID, 'init',
        clickmap: true
        trackLinks: true
        accurateTrackBounce: true
        webvisor: true
        trackHash: true
    else if typeof window.ym is 'function'
      window.ym METRIKA_ID, 'hit', window.location.href

  # Проверка при каждом переходе Turbolinks
  $(document).on 'turbolinks:load', ->
    $banner = $('#cookie-banner')
    consent = getCookie(COOKIE_NAME)

    unless consent
      $banner.fadeIn(250)
    else if consent is 'accepted'
      $banner.hide()
      initYandexMetrika()

  # Скрываем баннер перед кэшированием страницы Turbolinks
  $(document).on 'turbolinks:before-cache', ->
    $('#cookie-banner').hide()

  # Клик по кнопке «Принять»
  $(document)
    .off('click.cookieConsent', '.js-cookie-accept')
    .on 'click.cookieConsent', '.js-cookie-accept', (e) ->
      e.preventDefault()
      setCookie(COOKIE_NAME, 'accepted', 365)
      $('#cookie-banner').fadeOut(200)
      initYandexMetrika()

  # Клик по кнопке «Только необходимые»
  $(document)
    .off('click.cookieConsent', '.js-cookie-decline')
    .on 'click.cookieConsent', '.js-cookie-decline', (e) ->
      e.preventDefault()
      setCookie(COOKIE_NAME, 'necessary', 365)
      $('#cookie-banner').fadeOut(200)
