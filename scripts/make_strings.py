#!/usr/bin/env python3
"""Writes ios/App/Localizable.xcstrings. Order: es fr de it pt-BR ja ko zh-Hans zh-Hant ru ar."""
import json, pathlib
import session_strings
LANGS = ["es","fr","de","it","pt-BR","ja","ko","zh-Hans","zh-Hant","ru","ar"]
S = {
"Breathe": ["Respirar","Respirer","Atmen","Respira","Respirar","呼吸","호흡","呼吸","呼吸","Дыхание","تنفّس"],
"Patterns": ["Ritmos","Rythmes","Muster","Schemi","Ritmos","パターン","패턴","节奏","節奏","Ритмы","الأنماط"],
"Progress": ["Progreso","Progrès","Fortschritt","Progressi","Progresso","進捗","진행","进度","進度","Прогресс","التقدّم"],
"Settings": ["Ajustes","Réglages","Einstellungen","Impostazioni","Ajustes","設定","설정","设置","設定","Настройки","الإعدادات"],
"Welcome to": ["Te damos la bienvenida a","Bienvenue dans","Willkommen bei","Benvenuto in","Boas-vindas ao","ようこそ","환영합니다","欢迎使用","歡迎使用","Добро пожаловать в","مرحبًا بك في"],
"Guided patterns": ["Ritmos guiados","Rythmes guidés","Geführte Muster","Schemi guidati","Ritmos guiados","ガイド付きパターン","안내 패턴","引导节奏","引導節奏","Ритмы с подсказками","أنماط موجّهة"],
"Box, 4-7-8, Relax and Coherent, or make your own.": ["Box, 4-7-8, Relax y Coherent, o crea el tuyo.","Box, 4-7-8, Relax et Coherent, ou créez le vôtre.","Box, 4-7-8, Relax und Coherent, oder erstelle dein eigenes.","Box, 4-7-8, Relax e Coherent, oppure creane uno tuo.","Box, 4-7-8, Relax e Coherent, ou crie o seu.","ボックス、4-7-8、リラックス、コヒーレント。自分のパターンも作れます。","박스, 4-7-8, 릴렉스, 코히어런트 중에서 고르거나 직접 만드세요.","方框、4-7-8、放松、协调，也可以自己创建。","方框、4-7-8、放鬆、協調，也可以自己建立。","Box, 4-7-8, Relax и Coherent, или создайте свой.","أنماط جاهزة، أو أنشئ نمطك الخاص."],
"Feel each breath": ["Siente cada respiración","Sentez chaque souffle","Spüre jeden Atemzug","Senti ogni respiro","Sinta cada respiração","呼吸を感じる","호흡을 느껴보세요","感受每一次呼吸","感受每一次呼吸","Почувствуйте каждый вдох","اشعر بكل نفس"],
"A soft tap marks every change, so your eyes can rest.": ["Un toque suave marca cada cambio, así tus ojos descansan.","Un léger tapotement marque chaque changement, vos yeux peuvent se reposer.","Ein sanftes Tippen markiert jeden Wechsel, deine Augen können ruhen.","Un lieve tocco segna ogni cambio, così gli occhi si riposano.","Um toque suave marca cada mudança, e seus olhos descansam.","切り替わるたびにやさしい振動。目を休められます。","바뀔 때마다 부드러운 진동이 울려 눈을 쉴 수 있어요.","每次切换都有轻柔的触感，让眼睛休息。","每次切換都有輕柔的觸感，讓眼睛休息。","Мягкий отклик отмечает каждую смену, глаза отдыхают.","نقرة خفيفة عند كل تغيير ليرتاح بصرك."],
"Keep a streak": ["Mantén una racha","Gardez une série","Bleib dran","Mantieni la serie","Mantenha a sequência","連続記録をつける","연속 기록 이어가기","保持连续记录","保持連續紀錄","Держите серию","حافظ على سلسلتك"],
"Sessions are logged so you can watch the days add up.": ["Las sesiones se registran para que veas cómo suman los días.","Les séances sont enregistrées pour voir les jours s'additionner.","Sitzungen werden gespeichert, damit du die Tage zählen siehst.","Le sessioni vengono registrate per vedere i giorni accumularsi.","As sessões ficam registradas para você ver os dias somarem.","セッションが記録され、日々の積み重ねが見えます。","세션이 기록되어 날이 쌓이는 모습을 볼 수 있어요.","会话会被记录，让你看到天数累积。","工作階段會被記錄，讓你看到天數累積。","Сеансы записываются, и вы видите, как копятся дни.","تُسجَّل الجلسات لترى الأيام تتراكم."],
"Everything stays on this device. No account, no tracking.": ["Todo se queda en este dispositivo. Sin cuenta, sin rastreo.","Tout reste sur cet appareil. Pas de compte, pas de suivi.","Alles bleibt auf diesem Gerät. Kein Konto, kein Tracking.","Tutto resta su questo dispositivo. Nessun account, nessun tracciamento.","Tudo fica neste dispositivo. Sem conta, sem rastreamento.","すべてこのデバイス内に保存されます。アカウントも追跡もありません。","모든 데이터는 이 기기에만 저장됩니다. 계정도 추적도 없습니다.","所有内容都保存在此设备上。无需账号，不做追踪。","所有內容都儲存在此裝置上。無需帳號，不做追蹤。","Всё остаётся на устройстве. Без аккаунта и без слежки.","كل شيء يبقى على هذا الجهاز. بلا حساب وبلا تتبّع."],
"Continue": ["Continuar","Continuer","Weiter","Continua","Continuar","続ける","계속","继续","繼續","Продолжить","متابعة"],
"Breathe in": ["Inhala","Inspirez","Einatmen","Inspira","Inspire","吸って","들이쉬세요","吸气","吸氣","Вдох","شهيق"],
"Breathe out": ["Exhala","Expirez","Ausatmen","Espira","Expire","吐いて","내쉬세요","呼气","呼氣","Выдох","زفير"],
"Hold": ["Mantén","Retenez","Halten","Trattieni","Segure","止めて","멈추세요","屏息","屏息","Задержка","احبس"],
"Breathing circle": ["Círculo de respiración","Cercle de respiration","Atemkreis","Cerchio del respiro","Círculo de respiração","呼吸の円","호흡 원","呼吸圆圈","呼吸圓圈","Круг дыхания","دائرة التنفّس"],
"%lld seconds": ["%lld segundos","%lld secondes","%lld Sekunden","%lld secondi","%lld segundos","%lld秒","%lld초","%lld秒","%lld 秒","%lld с","%lld ثانية"],
"Not started": ["Sin empezar","Pas commencé","Nicht gestartet","Non iniziato","Não iniciado","開始前","시작 전","未开始","未開始","Не начато","لم تبدأ"],
"End": ["Terminar","Terminer","Beenden","Termina","Encerrar","終了","종료","结束","結束","Завершить","إنهاء"],
"Length": ["Duración","Durée","Dauer","Durata","Duração","長さ","길이","时长","時長","Длительность","المدة"],
"%lld min": ["%lld min","%lld min","%lld Min.","%lld min","%lld min","%lld分","%lld분","%lld 分钟","%lld 分鐘","%lld мин","%lld د"],
"Begin": ["Empezar","Commencer","Starten","Inizia","Começar","開始","시작","开始","開始","Начать","ابدأ"],
"Pattern": ["Ritmo","Rythme","Muster","Schema","Ritmo","パターン","패턴","节奏","節奏","Ритм","النمط"],
"Choose a breathing pattern": ["Elige un ritmo de respiración","Choisissez un rythme de respiration","Atemmuster wählen","Scegli uno schema di respirazione","Escolha um ritmo de respiração","呼吸パターンを選択","호흡 패턴 선택","选择呼吸节奏","選擇呼吸節奏","Выберите ритм дыхания","اختر نمط التنفّس"],
"%@ left": ["quedan %@","reste %@","noch %@","restano %@","restam %@","残り%@","%@ 남음","剩余 %@","剩餘 %@","осталось %@","متبقّي %@"],
"Box": ["Cuadrada","Carrée","Box","Box","Quadrada","ボックス","박스","方框","方框","Квадрат","المربّع"],
"4-7-8": ["4-7-8"]*11,
"Relax": ["Relajar","Détente","Entspannen","Relax","Relaxar","リラックス","릴렉스","放松","放鬆","Расслабление","استرخاء"],
"Coherent": ["Coherente","Cohérente","Kohärent","Coerente","Coerente","コヒーレント","코히어런트","协调","協調","Когерентное","متناغم"],
"Built in": ["Incluidos","Intégrés","Integriert","Inclusi","Incluídos","内蔵","기본 제공","内置","內建","Встроенные","مدمجة"],
"Yours": ["Tuyos","Les vôtres","Deine","Tuoi","Seus","あなたの","내 패턴","你的","你的","Ваши","أنماطك"],
"Make your own rhythm with the + button.": ["Crea tu propio ritmo con el botón +.","Créez votre rythme avec le bouton +.","Erstelle dein eigenes Muster mit +.","Crea il tuo ritmo con il pulsante +.","Crie seu ritmo com o botão +.","＋ボタンで自分のリズムを作れます。","+ 버튼으로 나만의 리듬을 만드세요.","点按 + 创建你自己的节奏。","點按 + 建立你自己的節奏。","Создайте свой ритм кнопкой +.","أنشئ إيقاعك بزر +."],
"Delete": ["Eliminar","Supprimer","Löschen","Elimina","Excluir","削除","삭제","删除","刪除","Удалить","حذف"],
"Edit": ["Editar","Modifier","Bearbeiten","Modifica","Editar","編集","편집","编辑","編輯","Изменить","تعديل"],
"New pattern": ["Nuevo ritmo","Nouveau rythme","Neues Muster","Nuovo schema","Novo ritmo","新しいパターン","새 패턴","新节奏","新節奏","Новый ритм","نمط جديد"],
"Name": ["Nombre","Nom","Name","Nome","Nome","名前","이름","名称","名稱","Название","الاسم"],
"Cancel": ["Cancelar","Annuler","Abbrechen","Annulla","Cancelar","キャンセル","취소","取消","取消","Отмена","إلغاء"],
"Save": ["Guardar","Enregistrer","Sichern","Salva","Salvar","保存","저장","存储","儲存","Сохранить","حفظ"],
"One breath takes %@ seconds.": ["Una respiración dura %@ segundos.","Un souffle dure %@ secondes.","Ein Atemzug dauert %@ Sekunden.","Un respiro dura %@ secondi.","Uma respiração leva %@ segundos.","1回の呼吸は%@秒です。","한 번의 호흡은 %@초입니다.","一次呼吸需要 %@ 秒。","一次呼吸需要 %@ 秒。","Один вдох-выдох длится %@ с.","النفس الواحد يستغرق %@ ثانية."],
"%@ s": ["%@ s","%@ s","%@ s","%@ s","%@ s","%@秒","%@초","%@ 秒","%@ 秒","%@ с","%@ ث"],
"day streak": ["días seguidos","jours de suite","Tage in Folge","giorni di fila","dias seguidos","日連続","일 연속","天连续","天連續","дней подряд","أيام متتالية"],
"min this week": ["min esta semana","min cette semaine","Min. diese Woche","min questa settimana","min nesta semana","分 今週","분 이번 주","分钟 本周","分鐘 本週","мин на неделе","د هذا الأسبوع"],
"sessions": ["sesiones","séances","Sitzungen","sessioni","sessões","セッション","세션","次会话","次工作階段","сеансов","جلسات"],
"History": ["Historial","Historique","Verlauf","Cronologia","Histórico","履歴","기록","历史","記錄","История","السجل"],
"No sessions yet. Your first one is a minute away.": ["Aún no hay sesiones. La primera está a un minuto.","Aucune séance. La première est à une minute.","Noch keine Sitzungen. Die erste ist eine Minute entfernt.","Nessuna sessione. La prima è a un minuto.","Nenhuma sessão ainda. A primeira está a um minuto.","まだセッションがありません。最初の1回は1分で終わります。","아직 세션이 없어요. 첫 세션은 1분이면 돼요.","还没有记录。第一次只需一分钟。","還沒有紀錄。第一次只需一分鐘。","Сеансов пока нет. Первый займёт минуту.","لا جلسات بعد. أول جلسة على بُعد دقيقة."],
"Theme": ["Tema","Thème","Design","Tema","Tema","テーマ","테마","主题","主題","Тема","السمة"],
"Background": ["Fondo","Arrière-plan","Hintergrund","Sfondo","Fundo","背景","배경","背景","背景","Фон","الخلفية"],
"Circle": ["Círculo","Cercle","Kreis","Cerchio","Círculo","円","원","圆圈","圓圈","Круг","الدائرة"],
"Button": ["Botón","Bouton","Taste","Pulsante","Botão","ボタン","버튼","按钮","按鈕","Кнопка","الزر"],
"Custom": ["Personalizado","Personnalisé","Eigenes","Personalizzato","Personalizado","カスタム","사용자 지정","自定义","自訂","Свой","مخصّص"],
"Night": ["Noche","Nuit","Nacht","Notte","Noite","夜","밤","夜晚","夜晚","Ночь","ليل"],
"Dusk": ["Crepúsculo","Crépuscule","Dämmerung","Crepuscolo","Crepúsculo","黄昏","해질녘","黄昏","黃昏","Сумерки","غسق"],
"Forest": ["Bosque","Forêt","Wald","Foresta","Floresta","森","숲","森林","森林","Лес","غابة"],
"Ember": ["Brasa","Braise","Glut","Brace","Brasa","燠火","잉걸불","余烬","餘燼","Угли","جمر"],
"Paper": ["Papel","Papier","Papier","Carta","Papel","紙","종이","纸张","紙張","Бумага","ورق"],
"Text colours adjust themselves so everything stays readable.": ["Los colores del texto se ajustan solos para que todo se lea bien.","Les couleurs du texte s'adaptent pour rester lisibles.","Textfarben passen sich an, damit alles lesbar bleibt.","I colori del testo si adattano per restare leggibili.","As cores do texto se ajustam para tudo ficar legível.","文字色は自動で調整され、常に読みやすさを保ちます。","텍스트 색상이 자동으로 조정되어 항상 읽기 쉬워요.","文字颜色会自动调整，保持清晰易读。","文字顏色會自動調整，保持清晰易讀。","Цвет текста подстраивается, чтобы всё читалось.","تتكيّف ألوان النص تلقائيًا ليبقى كل شيء مقروءًا."],
"Haptics": ["Respuesta háptica","Retour haptique","Haptik","Feedback aptico","Resposta tátil","触覚フィードバック","햅틱","触感反馈","觸覺回饋","Тактильный отклик","الاهتزاز اللمسي"],
"A tap at each change of breath. Works on iPhone and Mac trackpads.": ["Un toque en cada cambio de respiración. Funciona en iPhone y en el trackpad del Mac.","Un tapotement à chaque changement de souffle. Fonctionne sur iPhone et trackpad Mac.","Ein Tippen bei jedem Atemwechsel. Funktioniert auf iPhone und Mac-Trackpads.","Un tocco a ogni cambio di respiro. Funziona su iPhone e trackpad Mac.","Um toque a cada mudança de respiração. Funciona no iPhone e no trackpad do Mac.","呼吸が切り替わるたびに振動します。iPhoneとMacのトラックパッドで使えます。","호흡이 바뀔 때마다 진동합니다. iPhone과 Mac 트랙패드에서 작동해요.","每次呼吸切换时轻触反馈。支持 iPhone 和 Mac 触控板。","每次呼吸切換時輕觸回饋。支援 iPhone 和 Mac 觸控板。","Отклик при каждой смене фазы. Работает на iPhone и трекпадах Mac.","نقرة عند كل تغيير في النفس. تعمل على iPhone ولوحات تتبّع Mac."],
"Open": ["Libre","Libre","Frei","Libero","Livre","フリー","자유","自由","自由","Свободно","حرّ"],
"Sit quietly": ["Siéntate en calma","Asseyez-vous au calme","Still sitzen","Siediti in silenzio","Sente-se em silêncio","静かに座る","조용히 앉기","安静地坐着","安靜地坐著","Посидите в тишине","اجلس بهدوء"],
"Timer only": ["Solo temporizador","Minuteur seul","Nur Timer","Solo timer","Só o timer","タイマーのみ","타이머만","仅计时","僅計時","Только таймер","مؤقّت فقط"],
"Be still": ["Quédate en calma","Restez calme","Sei still","Resta in quiete","Fique em calma","静かに","고요히","静下来","靜下來","Спокойно","اهدأ"],
"Sound": ["Sonido","Son","Ton","Suono","Som","サウンド","소리","声音","聲音","Звук","الصوت"],
"A soft tone at each change of breath: higher in, lower out.": ["Un tono suave en cada cambio de respiración: más agudo al inhalar, más grave al exhalar.","Un son doux à chaque changement de souffle : plus aigu à l'inspiration, plus grave à l'expiration.","Ein sanfter Ton bei jedem Atemwechsel: höher beim Einatmen, tiefer beim Ausatmen.","Un suono delicato a ogni cambio di respiro: più acuto inspirando, più grave espirando.","Um tom suave a cada mudança de respiração: mais agudo ao inspirar, mais grave ao expirar.","呼吸が切り替わるたびにやさしい音。吸うときは高く、吐くときは低く。","호흡이 바뀔 때마다 부드러운 소리. 들이쉴 때는 높게, 내쉴 때는 낮게.","每次呼吸转换时响起柔和的音:吸气偏高,呼气偏低。","每次呼吸轉換時響起柔和的音:吸氣偏高,呼氣偏低。","Мягкий звук при каждой смене дыхания: выше на вдохе, ниже на выдохе.","نغمة هادئة عند كل تغيّر في التنفّس: أعلى عند الشهيق وأخفض عند الزفير."],
"Kind words with each breath": ["Palabras amables en cada respiración","Des mots doux à chaque souffle","Gute Worte bei jedem Atemzug","Parole gentili a ogni respiro","Palavras gentis a cada respiração","呼吸ごとにやさしい言葉","호흡마다 따뜻한 말","每次呼吸配一句暖心话","每次呼吸配一句暖心話","Добрые слова с каждым вдохом","كلمات لطيفة مع كل نفس"],
"Daily reminder": ["Recordatorio diario","Rappel quotidien","Tägliche Erinnerung","Promemoria giornaliero","Lembrete diário","毎日のリマインダー","매일 알림","每日提醒","每日提醒","Ежедневное напоминание","تذكير يومي"],
"Time": ["Hora","Heure","Uhrzeit","Ora","Hora","時刻","시간","时间","時間","Время","الوقت"],
"Notifications are off for Airwell. Turn them on in system Settings.": ["Las notificaciones de Airwell están desactivadas. Actívalas en Ajustes.","Les notifications d'Airwell sont désactivées. Activez-les dans Réglages.","Mitteilungen für Airwell sind aus. Aktiviere sie in den Einstellungen.","Le notifiche di Airwell sono disattivate. Attivale in Impostazioni.","As notificações do Airwell estão desativadas. Ative-as nos Ajustes.","Airwellの通知がオフです。設定でオンにしてください。","Airwell 알림이 꺼져 있어요. 설정에서 켜 주세요.","Airwell 的通知已关闭。请在系统设置中开启。","Airwell 的通知已關閉。請在系統設定中開啟。","Уведомления Airwell выключены. Включите их в настройках.","إشعارات Airwell متوقفة. فعّلها من الإعدادات."],
"Support": ["Soporte","Assistance","Support","Supporto","Suporte","サポート","지원","支持","支援","Поддержка","الدعم"],
"Your patterns and history stay on this device.": ["Tus ritmos y tu historial se quedan en este dispositivo.","Vos rythmes et votre historique restent sur cet appareil.","Deine Muster und dein Verlauf bleiben auf diesem Gerät.","I tuoi schemi e la cronologia restano su questo dispositivo.","Seus ritmos e histórico ficam neste dispositivo.","パターンと履歴はこのデバイスにのみ保存されます。","패턴과 기록은 이 기기에만 저장됩니다.","你的节奏和历史记录只保存在此设备上。","你的節奏和歷史記錄只儲存在此裝置上。","Ваши ритмы и история остаются на устройстве.","تبقى أنماطك وسجلّك على هذا الجهاز."],
"Save to Apple Health": ["Guardar en Salud","Enregistrer dans Santé","In Health sichern","Salva in Salute","Salvar no Saúde","ヘルスケアに保存","건강 앱에 저장","存储到健康","儲存至健康","Сохранять в Здоровье","الحفظ في تطبيق صحتي"],
"Each session is saved as Mindful Minutes. Airwell reads nothing from Health.": ["Cada sesión se guarda como Minutos de atención plena. Airwell no lee nada de Salud.","Chaque séance est enregistrée en Minutes de pleine conscience. Airwell ne lit rien dans Santé.","Jede Sitzung wird als Achtsamkeitsminuten gesichert. Airwell liest nichts aus Health.","Ogni sessione viene salvata come Minuti di consapevolezza. Airwell non legge nulla da Salute.","Cada sessão é salva como Minutos de atenção plena. O Airwell não lê nada do Saúde.","各セッションはマインドフルネスの時間として保存されます。Airwellはヘルスケアから何も読み取りません。","각 세션은 마음챙김 시간으로 저장됩니다. Airwell은 건강 앱에서 아무것도 읽지 않습니다.","每次练习都会存为正念分钟数。Airwell 不会读取健康中的任何数据。","每次練習都會存為正念分鐘數。Airwell 不會讀取健康中的任何資料。","Каждый сеанс сохраняется как минуты осознанности. Airwell ничего не читает из Здоровья.","تُحفظ كل جلسة كدقائق يقظة ذهنية. لا يقرأ Airwell أي شيء من تطبيق صحتي."],
"Airwell can't write to Health. Allow it in the Health app under Sharing, Apps, Airwell.": ["Airwell no puede escribir en Salud. Permítelo en la app Salud, en Compartir, Apps, Airwell.","Airwell ne peut pas écrire dans Santé. Autorisez-le dans l'app Santé, sous Partage, Apps, Airwell.","Airwell kann nicht in Health schreiben. Erlaube es in der Health-App unter Teilen, Apps, Airwell.","Airwell non può scrivere in Salute. Consentilo nell'app Salute, in Condivisione, App, Airwell.","O Airwell não pode gravar no Saúde. Permita no app Saúde, em Compartilhamento, Apps, Airwell.","Airwellはヘルスケアに書き込めません。ヘルスケアAppの「共有」>「App」>「Airwell」で許可してください。","Airwell이 건강 앱에 기록할 수 없습니다. 건강 앱의 공유 > 앱 > Airwell에서 허용하세요.","Airwell 无法写入健康。请在健康 App 的“共享”>“App”>“Airwell”中允许。","Airwell 無法寫入健康。請在健康 App 的「分享」>「App」>「Airwell」中允許。","Airwell не может записывать в Здоровье. Разрешите это в приложении «Здоровье»: Доступ, Приложения, Airwell.","لا يمكن لـ Airwell الكتابة في تطبيق صحتي. اسمح بذلك من تطبيق صحتي ضمن المشاركة، التطبيقات، Airwell."],
"Streak": ["Racha","Série","Serie","Serie","Sequência","連続記録","연속 기록","连续天数","連續天數","Серия","السلسلة"],
"Your streak and this week.": ["Tu racha y esta semana.","Votre série et cette semaine.","Deine Serie und diese Woche.","La tua serie e questa settimana.","Sua sequência e esta semana.","連続記録と今週の記録。","연속 기록과 이번 주.","你的连续天数和本周。","你的連續天數和本週。","Ваша серия и эта неделя.","سلسلتك وهذا الأسبوع."],
"%lld day streak, %lld of 7 days this week": ["Racha de %1$lld días, %2$lld de 7 días esta semana","Série de %1$lld jours, %2$lld jours sur 7 cette semaine","Serie von %1$lld Tagen, %2$lld von 7 Tagen diese Woche","Serie di %1$lld giorni, %2$lld giorni su 7 questa settimana","Sequência de %1$lld dias, %2$lld de 7 dias nesta semana","%1$lld日連続、今週は7日中%2$lld日","%1$lld일 연속, 이번 주 7일 중 %2$lld일","连续 %1$lld 天,本周 7 天中有 %2$lld 天","連續 %1$lld 天,本週 7 天中有 %2$lld 天","Серия %1$lld дн., на этой неделе %2$lld из 7 дней","سلسلة %1$lld يوم، %2$lld من 7 أيام هذا الأسبوع"],
"Time to breathe": ["Hora de respirar","C'est l'heure de respirer","Zeit zum Atmen","È ora di respirare","Hora de respirar","呼吸の時間です","숨 쉴 시간이에요","该呼吸了","該呼吸了","Время подышать","حان وقت التنفّس"],
"A few minutes is enough.": ["Unos minutos bastan.","Quelques minutes suffisent.","Ein paar Minuten genügen.","Bastano pochi minuti.","Alguns minutos bastam.","数分で十分です。","몇 분이면 충분해요.","几分钟就够了。","幾分鐘就夠了。","Достаточно нескольких минут.","بضع دقائق تكفي."],
}
S.update(session_strings.S)
cat = {"sourceLanguage":"en","version":"1.0","strings":{}}
for k,v in S.items():
    assert len(v)==len(LANGS),k
    cat["strings"][k]={"extractionState":"manual","localizations":{l:{"stringUnit":{"state":"translated","value":t}} for l,t in zip(LANGS,v)}}
out=pathlib.Path(__file__).resolve().parent.parent/"ios/App/Localizable.xcstrings"
out.write_text(json.dumps(cat,ensure_ascii=False,indent=2)+"\n")
# The Health permission sheet's line, in InfoPlist.xcstrings so it is translated too.
PLIST = {"NSHealthUpdateUsageDescription": ["Airwell guarda cada sesión de respiración en Salud como Minutos de atención plena. No lee nada.","Airwell enregistre chaque séance de respiration dans Santé en Minutes de pleine conscience. Il ne lit rien.","Airwell sichert jede Atemsitzung in Health als Achtsamkeitsminuten. Es liest nichts.","Airwell salva ogni sessione di respirazione in Salute come Minuti di consapevolezza. Non legge nulla.","O Airwell salva cada sessão de respiração no Saúde como Minutos de atenção plena. Não lê nada.","Airwellは呼吸セッションをマインドフルネスの時間としてヘルスケアに保存します。何も読み取りません。","Airwell은 각 호흡 세션을 마음챙김 시간으로 건강 앱에 저장합니다. 아무것도 읽지 않습니다.","Airwell 会把每次呼吸练习作为正念分钟数存入健康,不读取任何数据。","Airwell 會把每次呼吸練習作為正念分鐘數存入健康,不讀取任何資料。","Airwell сохраняет каждый сеанс дыхания в Здоровье как минуты осознанности. Ничего не читает.","يحفظ Airwell كل جلسة تنفّس في تطبيق صحتي كدقائق يقظة ذهنية. ولا يقرأ أي شيء."]}
plist = {"sourceLanguage":"en","version":"1.0","strings":{}}
for k,v in PLIST.items():
    assert len(v)==len(LANGS),k
    plist["strings"][k]={"extractionState":"manual","localizations":{l:{"stringUnit":{"state":"translated","value":t}} for l,t in zip(LANGS,v)}}
(out.parent/"InfoPlist.xcstrings").write_text(json.dumps(plist,ensure_ascii=False,indent=2)+"\n")
print(len(S),"strings x",len(LANGS),"languages")
