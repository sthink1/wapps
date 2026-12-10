"""Isolated Chromium UI fixture, no WA server, credentials or network.
Requires Python Playwright and locally installed Chromium. Run from any directory.
Not an iOS/Safari compatibility test.
"""
from pathlib import Path
import os
from playwright.sync_api import sync_playwright

root = Path(__file__).resolve().parents[2]
shared = (root / 'httpdocs/js/FTPictures.js').read_text()
controller = (root / 'httpdocs/js/FTPerson.js').read_text()
start = controller.index('function showImageContextMenu(')
end = controller.index('async function loadImages()', start)
html = (root / 'httpdocs/FTPerson.html').read_text()
css = html[html.index('<style>')+7:html.index('</style>')]
fixture = '''<html><head><meta name="viewport" content="width=device-width, initial-scale=1.0"><style>''' + css + '''</style></head><body style="height:1800px"><div class="profile-col"><img id="photo" alt="Synthetic test" width="145" height="170" src="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='145' height='170'%3E%3Crect width='145' height='170' fill='gray'/%3E%3C/svg%3E"></div><div class="image-context-menu" id="imageContextMenu"><button id="zoomPictureMenuBtn">ZOOM IN ON PICTURE</button><button id="makeProfileMenuBtn">MAKE PROFILE PICTURE</button></div><div class="modal" id="pictureZoomModal"><img id="pictureZoomImage"></div></body></html>'''
with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.environ.get('CHROMIUM_PATH','/usr/bin/chromium'), args=['--no-sandbox','--disable-dev-shm-usage'])
    context = browser.new_context(viewport={'width':390,'height':844},has_touch=True,is_mobile=True,offline=True)
    page = context.new_page()
    page.set_content(fixture)
    page.add_script_tag(content=shared)
    page.add_script_tag(content="let contextImageID=null,contextImageUrl='',contextImageAlt='',contextImageElement=null,opens=0;const $=id=>document.getElementById(id);const safeImageUrl=s=>s;"+controller[start:end]+";FTPictures.bindOptions($('photo'),(el,x,y,k)=>{opens++;showImageContextMenu(el,x,y,42,false,k);});document.addEventListener('click',e=>{if(!e.target.closest('#imageContextMenu'))hideImageContextMenu();});window.addEventListener('scroll',hideImageContextMenu);")
    photo=page.locator('#photo'); menu=page.locator('#imageContextMenu'); box=photo.bounding_box(); x=box['x']+box['width']/2; y=box['y']+box['height']/2
    def reset(): page.evaluate('hideImageContextMenu();opens=0;')
    def opened(n=1): assert menu.is_visible() and page.evaluate('opens')==n
    photo.click(button='right'); opened(); print('PASS Chromium real mouse right-click')
    reset(); photo.click(); opened(); print('PASS Chromium real mouse click')
    reset(); page.touchscreen.tap(x,y); opened(); print('PASS Chromium real touch tap')
    reset(); cdp=context.new_cdp_session(page)
    def touch(kind, points): cdp.send('Input.dispatchTouchEvent',{'type':kind,'touchPoints':points})
    touch('touchStart',[{'x':x,'y':y}]); page.wait_for_timeout(650); opened(); touch('touchEnd',[]); page.wait_for_timeout(100); opened(); print('PASS Chromium real touch hold and release: one menu')
    reset(); touch('touchStart',[{'x':x,'y':y}]); touch('touchMove',[{'x':x,'y':y-70}]); page.wait_for_timeout(650); touch('touchEnd',[]); page.wait_for_timeout(100); assert not menu.is_visible() and page.evaluate('opens')==0; print('PASS Chromium real touch movement cancels hold')
    photo.focus(); page.wait_for_timeout(350); reset(); page.keyboard.press('Enter'); opened(); assert page.locator('#zoomPictureMenuBtn').evaluate('(e)=>document.activeElement===e'); print('PASS Chromium keyboard opens and focuses options')
    reset(); page.evaluate("showImageContextMenu($('photo'),389,843,42,false)"); b=menu.bounding_box(); assert b['x']>=0 and b['y']>=0 and b['x']+b['width']<=391 and b['y']+b['height']<=845; print('PASS Chromium actual menu bounds near viewport edge')
    print('7/7 PASS; Chromium',browser.version,'(isolated fixture, not iPhone Safari)')
    browser.close()
