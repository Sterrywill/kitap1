<!DOCTYPE html>
<html lang="tr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
    <title>Akıllı Kitaplığım v20 - Net Odak Barkod</title>
    <script src="https://cdn.jsdelivr.net/npm/@zxing/library@latest"></script>
    <style>
        :root { --wood: #3e2723; --shelf-shadow: #1b110f; --accent: #ffb74d; --bg: #121212; --done-color: #2e7d32; }
        body { font-family: 'Segoe UI', sans-serif; background: var(--bg); margin: 0; color: white; overflow: hidden; height: 100vh; display: flex; flex-direction: column; }

        .admin-panel { background: #1f1f1f; padding: 10px 15px; display: flex; flex-wrap: wrap; gap: 10px; z-index: 1000; box-shadow: 0 4px 15px rgba(0,0,0,0.6); align-items: center; }
        .input-group { display: flex; flex: 1; gap: 5px; min-width: 150px; }
        .input-box { flex: 1; padding: 10px; border-radius: 6px; border: 1px solid #444; background: #333; color: white; font-size: 13px; }
        .btn-ui { padding: 10px 12px; border-radius: 6px; border: none; font-weight: bold; cursor: pointer; font-size: 12px; transition: 0.2s; }
        .scan-btn { background: #00897b; color: white; display: flex; align-items: center; gap: 5px; }
        .main-total-counter { background: #333; padding: 10px 20px; border-radius: 8px; color: #fff; font-weight: bold; border-right: 4px solid var(--accent); margin-left: auto; }

        /* LENS EKRANI */
        #lens-container { display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: #000; z-index: 3000; flex-direction: column; }
        #lens-video { width: 100%; height: 75%; object-fit: cover; }
        .lens-ui { width: 100%; height: 25%; background: #121212; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 10px; }
        .capture-btn { width: 70px; height: 70px; border-radius: 50%; border: 5px solid white; background: transparent; cursor: pointer; position: relative; }
        .capture-btn::after { content: ''; position: absolute; top: 5px; left: 5px; right: 5px; bottom: 5px; background: white; border-radius: 50%; }
        .lens-guide { position: absolute; top: 25%; left: 10%; width: 80%; height: 180px; border: 2px solid var(--accent); border-radius: 15px; box-shadow: 0 0 0 5000px rgba(0,0,0,0.4); pointer-events: none; }
        .lens-guide::before { content: "BARKODU BURAYA ALIN"; position: absolute; top: -25px; left: 0; width: 100%; text-align: center; color: var(--accent); font-size: 12px; font-weight: bold; }

        /* KİTAPLIK */
        .main-container { display: flex; flex: 1; overflow: hidden; gap: 15px; padding: 15px; }
        .bookshelf-side { flex: 1; display: flex; flex-direction: column; background: rgba(255,255,255,0.02); border-radius: 12px; padding: 10px; border: 1px solid rgba(255,255,255,0.05); }
        .side-header { display: flex; justify-content: space-between; align-items: center; background: #1f1f1f; padding: 10px; border-radius: 8px; margin-bottom: 15px; border-bottom: 3px solid var(--accent); }
        .side-counter { background: rgba(0,0,0,0.3); padding: 2px 8px; border-radius: 10px; font-size: 12px; color: var(--accent); }
        .shelf-container { display: flex; flex-direction: column; gap: 35px; overflow-y: auto; }
        .shelf { background: var(--wood); border-bottom: 15px solid var(--shelf-shadow); min-height: 90px; display: flex; align-items: flex-end; padding: 0 5px; flex-wrap: wrap; border-radius: 2px; }

        .book { width: 42px; height: 85px; margin: 0 3px 2px 3px; cursor: pointer; display: flex; align-items: center; justify-content: center; font-size: 8px; font-weight: bold; color: white; text-align: center; writing-mode: vertical-rl; border-radius: 2px 4px 4px 2px; box-shadow: 2px 0 5px rgba(0,0,0,0.5); background-color: #5d4037; background-size: cover; position: relative; border-left: 2px solid rgba(255,255,255,0.2); }
        .book-title-overlay { background: rgba(0,0,0,0.8); width: 100%; padding: 5px 0; }

        .modal { display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.92); z-index: 4000; justify-content: center; align-items: center; }
        .modal-content { background: #252525; width: 85%; max-width: 400px; padding: 25px; border-radius: 15px; }
        
        @media (max-width: 768px) { .main-container { flex-direction: column; overflow-y: auto; } body { overflow: auto; } .shelf-container { height: auto; } }
    </style>
</head>
<body>

<div class="admin-panel">
    <button class="btn-ui scan-btn" onclick="openLens()"><span>📷</span> BARKOD ÇEK</button>
    <div class="input-group">
        <input type="text" id="bookTitleInput" class="input-box" placeholder="Kitap Adı...">
        <button class="btn-ui" style="background:var(--accent);" onclick="addNewBook()">EKLE</button>
    </div>
    <div class="main-total-counter">TOPLAM: <span id="totalCounter">0</span></div>
</div>

<div id="lens-container">
    <video id="lens-video" autoplay playsinline></video>
    <div class="lens-guide"></div>
    <div class="lens-ui">
        <p id="lens-status" style="margin:0; font-size:12px; color:#aaa;">Barkodu netleştirin ve butona basın</p>
        <button class="capture-btn" onclick="captureAndScan()"></button>
        <button class="btn-ui" style="background:#b71c1c; color:white;" onclick="closeLens()">KAPAT</button>
    </div>
    <canvas id="lens-canvas" style="display:none;"></canvas>
</div>

<div class="main-container">
    <div class="bookshelf-side">
        <div class="side-header">
            <span>📚 OKUYACAKLARIM</span>
            <span class="side-counter" id="unreadCount">0</span>
        </div>
        <div class="shelf-container" id="unread-shelves">
            <div class="shelf"></div><div class="shelf"></div><div class="shelf"></div><div class="shelf"></div>
        </div>
    </div>
    <div class="bookshelf-side">
        <div class="side-header" style="border-bottom-color:var(--done-color);">
            <span style="color:#81c784;">✅ OKUDUKLARIM</span>
            <span class="side-counter" id="readCount" style="color:#81c784;">0</span>
        </div>
        <div class="shelf-container" id="read-shelves">
            <div class="shelf"></div><div class="shelf"></div><div class="shelf"></div><div class="shelf"></div>
        </div>
    </div>
</div>

<div id="bookModal" class="modal">
    <div class="modal-content">
        <h3 id="mTitle" style="margin-top:0;">Kitap İşlemi</h3>
        <button class="btn-ui" style="width:100%; background:#0288d1; color:white; margin-bottom:12px;" onclick="moveBook()">DİĞER RAFA TAŞI</button>
        <button class="btn-ui" style="width:100%; background:#b71c1c; color:white; margin-bottom:12px;" onclick="deleteBook()">KİTABI SİL</button>
        <button class="btn-ui" style="width:100%; background:#444; color:white;" onclick="closeModal()">İPTAL</button>
    </div>
</div>

<script>
    const codeReader = new ZXing.BrowserMultiFormatReader();
    let editingBook = null;

    window.onload = () => {
        const saved = JSON.parse(localStorage.getItem('myLibrary_v20') || '[]');
        saved.forEach(data => createBookElement(data));
        updateCounters();
    };

    async function openLens() {
        document.getElementById('lens-container').style.display = 'flex';
        const video = document.getElementById('lens-video');
        
        try {
            const constraints = {
                video: {
                    facingMode: "environment",
                    width: { ideal: 1920 },
                    height: { ideal: 1080 },
                    advanced: [{ focusMode: "continuous" }]
                }
            };
            const stream = await navigator.mediaDevices.getUserMedia(constraints);
            video.srcObject = stream;
            
            // Odaklama desteği kontrolü ve tetikleme
            const track = stream.getVideoTracks()[0];
            const capabilities = track.getCapabilities();
            if (capabilities.focusMode && capabilities.focusMode.includes('continuous')) {
                await track.applyConstraints({ advanced: [{ focusMode: 'continuous' }] });
            }
        } catch (err) {
            console.warn("Gelişmiş odaklama başarısız, temel moda dönülüyor.");
            const basicStream = await navigator.mediaDevices.getUserMedia({ video: { facingMode: "environment" } });
            video.srcObject = basicStream;
        }
    }

    function closeLens() {
        const video = document.getElementById('lens-video');
        if (video.srcObject) video.srcObject.getTracks().forEach(track => track.stop());
        document.getElementById('lens-container').style.display = 'none';
    }

    async function captureAndScan() {
        const video = document.getElementById('lens-video');
        const canvas = document.getElementById('lens-canvas');
        const context = canvas.getContext('2d');
        const status = document.getElementById('lens-status');

        status.innerText = "Analiz ediliyor...";
        
        canvas.width = video.videoWidth;
        canvas.height = video.videoHeight;
        context.drawImage(video, 0, 0, canvas.width, canvas.height);

        try {
            const result = await codeReader.decodeFromCanvas(canvas);
            if (result) {
                if(navigator.vibrate) navigator.vibrate(200);
                closeLens();
                fetchBook(result.text);
            }
        } catch (err) {
            status.innerText = "Okunamadı! Lütfen daha uzaktan ve net çekin.";
            status.style.color = "#ff5252";
            setTimeout(() => { status.innerText = "Barkodu netleştirin ve butona basın"; status.style.color = "#aaa"; }, 2000);
        }
    }

    async function fetchBook(isbn) {
        try {
            const res = await fetch(`https://www.googleapis.com/books/v1/volumes?q=isbn:${isbn}`);
            const data = await res.json();
            if (data.items) {
                const info = data.items[0].volumeInfo;
                addNewBook(info.title, info.imageLinks ? info.imageLinks.thumbnail.replace('http:', 'https:') : '');
            } else { alert("Kitap bulunamadı (ISBN: " + isbn + ")"); }
        } catch (e) { alert("Arama hatası!"); }
    }

    function addNewBook(titleOverride, cover = '') {
        const title = titleOverride || document.getElementById('bookTitleInput').value;
        if (!title) return;
        const data = { title, cover, isRead: false };
        createBookElement(data);
        saveLibrary();
        document.getElementById('bookTitleInput').value = '';
    }

    function createBookElement(data) {
        const book = document.createElement('div');
        book.className = 'book';
        if(data.cover) book.style.backgroundImage = `url('${data.cover}')`;
        book.innerHTML = `<div class="book-title-overlay">${data.title}</div>`;
        book.dataset.info = JSON.stringify(data);
        book.onclick = () => openModal(book);
        const sideId = data.isRead ? 'read-shelves' : 'unread-shelves';
        const targetShelf = document.getElementById(sideId).querySelector('.shelf:empty') || document.getElementById(sideId).querySelectorAll('.shelf')[0];
        
        // Raf doluluk kontrolü
        let shelves = document.getElementById(sideId).querySelectorAll('.shelf');
        let target = shelves[0];
        for(let s of shelves) { if(s.children.length < 8) { target = s; break; } }
        target.appendChild(book);
    }

    function openModal(book) { editingBook = book; document.getElementById('bookModal').style.display = 'flex'; }
    function closeModal() { document.getElementById('bookModal').style.display = 'none'; }

    function moveBook() {
        const data = JSON.parse(editingBook.dataset.info);
        data.isRead = !data.isRead;
        editingBook.remove();
        createBookElement(data);
        saveLibrary();
        closeModal();
    }

    function deleteBook() { if(confirm("Silinsin mi?")) { editingBook.remove(); saveLibrary(); closeModal(); } }

    function saveLibrary() {
        const books = document.querySelectorAll('.book');
        const data = Array.from(books).map(b => JSON.parse(b.dataset.info));
        localStorage.setItem('myLibrary_v20', JSON.stringify(data));
        updateCounters();
    }

    function updateCounters() {
        const unread = document.getElementById('unread-shelves').querySelectorAll('.book').length;
        const read = document.getElementById('read-shelves').querySelectorAll('.book').length;
        document.getElementById('unreadCount').innerText = unread;
        document.getElementById('readCount').innerText = read;
        document.getElementById('totalCounter').innerText = unread + read;
    }
</script>
</body>
</html>
