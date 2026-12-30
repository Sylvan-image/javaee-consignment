<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="购物车"/>
    <jsp:param name="active" value="cart"/>
</jsp:include>

<style>
  /* 失效商品：颜色 + 文字双通道标识，不依赖单一颜色 */
  .f-cart-off td { background: var(--cream); color: var(--muted); }
  .f-cart-off td img { filter: grayscale(1); opacity: .55; }
  .f-cart-off td a { color: var(--muted); }
  .f-cart-off .f-num { text-decoration: line-through; text-decoration-color: var(--line-strong); }
  .f-tag-off { border-color: var(--line-strong); color: var(--muted); background: var(--sand); }
  .f-cart-tip { color: var(--muted); font-size: 12px; margin-top: 5px; }

  /* 支付前小票：咖啡店热敏纸风格 */
  .rc-overlay {
    position: fixed; inset: 0; z-index: 999; display: none;
    align-items: center; justify-content: center; padding: 20px;
    background: rgba(20, 17, 15, .55);
  }
  .rc-overlay.is-open { display: flex; }
  .rc-paper {
    position: relative; width: 340px; max-width: 100%; max-height: 88vh; overflow: auto;
    background: #fdfbf7; color: #14110f; border: 1px solid #e5e0d8;
    padding: 26px 24px 24px; box-shadow: 0 18px 50px rgba(0, 0, 0, .32);
    font-family: "Courier New", Consolas, monospace; font-size: 13px; line-height: 1.5;
  }
  .rc-paper::after {
    content: ""; position: absolute; left: 0; right: 0; bottom: -8px; height: 8px;
    background:
      linear-gradient(-45deg, transparent 33.333%, #fdfbf7 33.333%, #fdfbf7 66.667%, transparent 66.667%),
      linear-gradient(45deg, transparent 33.333%, #fdfbf7 33.333%, #fdfbf7 66.667%, transparent 66.667%);
    background-size: 16px 16px; background-position: 0 0;
  }
  .rc-brand { font-family: var(--serif); font-size: 24px; letter-spacing: .18em; text-align: center; margin: 0; }
  .rc-sub { text-align: center; font-size: 10px; letter-spacing: .16em; color: #8b847c; margin: 4px 0 14px; }
  .rc-dash { border: 0; border-top: 1px dashed #b9b1a6; margin: 12px 0; }
  .rc-line { display: flex; justify-content: space-between; gap: 14px; margin: 5px 0; }
  .rc-line .rc-name { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
  .rc-line .rc-amt { white-space: nowrap; font-variant-numeric: tabular-nums; }
  .rc-line.is-fee { color: #6d665e; font-size: 12px; }
  .rc-total { display: flex; justify-content: space-between; gap: 14px; font-size: 17px; font-weight: 700; margin-top: 4px; }
  .rc-foot { text-align: center; font-size: 10px; letter-spacing: .16em; color: #8b847c; margin-top: 16px; }
  .rc-note { font-size: 11px; color: #8b847c; margin: 10px 0 0; }
  .rc-ship { margin-top: 4px; }
  .rc-ship-title { font-size: 11px; letter-spacing: .1em; color: #8b847c; margin-bottom: 8px; }
  .rc-field { display: block; margin-bottom: 9px; }
  .rc-field > span { display: block; font-size: 11px; color: #6d665e; margin-bottom: 3px; }
  .rc-field input {
    width: 100%; box-sizing: border-box; padding: 7px 8px;
    border: 1px solid #b9b1a6; background: #fff; color: #14110f;
    font-family: var(--sans); font-size: 13px; border-radius: 2px;
  }
  .rc-field input:focus { outline: 2px solid #b08a4a; outline-offset: 0; }
  .rc-err { min-height: 16px; color: #a12b34; font-size: 11px; margin-top: 2px; }
  .rc-actions { display: flex; gap: 10px; margin-top: 18px; }
  .rc-actions .f-btn { flex: 1; font-family: var(--sans); letter-spacing: .04em; }
</style>

<div class="f-head">
    <div class="eyebrow">Cart</div>
    <h1>购物车</h1>
    <p>每件商品为独立实物孤品，固定 1 件、不可加减数量；结算会生成一笔待支付订单，可在「订单」页完成模拟支付。</p>
</div>

<c:if test="${hasInvalid}">
    <div class="f-notice f-notice-bad" role="alert">
        购物车中有商品已下架或已售出，不能参与结算。请先点「移除」清理，再结算下单。
    </div>
</c:if>

<c:choose>
    <c:when test="${empty items}">
        <div class="f-empty">
            <h2>购物车还是空的</h2>
            <p class="f-muted">去商品页挑一件经过鉴定的商品吧。</p>
            <a class="f-btn" href="${ctx}/front/mall">去逛逛</a>
        </div>
    </c:when>
    <c:otherwise>
        <table class="f-table">
            <thead>
            <tr>
                <th scope="col" style="width:80px">图片</th>
                <th scope="col">商品</th>
                <th scope="col" style="width:120px">单价</th>
                <th scope="col" style="width:90px">数量</th>
                <th scope="col" style="width:130px">小计</th>
                <th scope="col" style="width:90px">操作</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${items}" var="it">
                <tr class="${it.productStatus != 1 ? 'f-cart-off' : ''}"
                    data-title="${fn:escapeXml(it.title)}" data-subtotal="${it.subtotal}"
                    data-status="${it.productStatus}">
                    <td><img src="${ctx}${it.coverUrl}" alt="${fn:escapeXml(it.title)}" loading="lazy"></td>
                    <td>
                        <a href="${ctx}/front/product/${it.productId}"><c:out value="${it.title}"/></a>
                        <c:if test="${it.productStatus != 1}">
                            <span class="f-tag f-tag-off" style="margin-left:8px">
                                <c:choose>
                                    <c:when test="${it.productStatus == 2}">已售出</c:when>
                                    <c:otherwise>已下架</c:otherwise>
                                </c:choose>
                            </span>
                            <div class="f-cart-tip">该商品不可购买，请移除后再结算</div>
                        </c:if>
                    </td>
                    <td class="f-num">¥<c:out value="${it.price}"/></td>
                    <td class="f-num">1 件</td>
                    <td class="f-num">¥<c:out value="${it.subtotal}"/></td>
                    <td>
                        <form method="post" action="${ctx}/front/cart/remove/${it.productId}" style="margin:0">
                            <button class="f-btn f-btn-outline f-btn-sm" type="submit">移除</button>
                        </form>
                    </td>
                </tr>
            </c:forEach>
            </tbody>
        </table>

        <div class="f-panel" style="margin-top:24px;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:16px">
            <div>
                <div class="f-muted">合计<c:if test="${hasInvalid}">（仅可结算商品，已排除下架/售出）</c:if></div>
                <div class="f-total">¥<c:out value="${total}"/></div>
                <div class="f-muted" style="margin-top:4px">每件均为独立孤品，包邮无运费；最终金额以小票为准</div>
            </div>
            <div class="f-row">
                <a class="f-btn f-btn-outline" href="${ctx}/front/mall">继续挑选</a>
                <form method="post" action="${ctx}/front/checkout" id="checkoutForm" style="margin:0">
                    <input type="hidden" name="receiverAddress" id="receiverAddressInput" value="">
                    <input type="hidden" name="receiverPhone" id="receiverPhoneInput" value="">
                    <button class="f-btn" type="button" id="openReceipt"
                            <c:if test="${hasInvalid}">disabled title="请先移除已下架或已售出的商品"</c:if>>结算下单</button>
                </form>
            </div>
        </div>
    </c:otherwise>
</c:choose>

<div class="rc-overlay" id="receiptOverlay" role="dialog" aria-modal="true" aria-label="费用汇总小票">
    <div class="rc-paper">
        <p class="rc-brand">AURUM</p>
        <div class="rc-sub">LUXURY CONSIGNMENT · RECEIPT</div>
        <hr class="rc-dash">
        <div id="rcGoods"></div>
        <hr class="rc-dash">
        <div class="rc-total"><span>TOTAL</span><span id="rcTotal">¥0.00</span></div>
        <hr class="rc-dash">
        <div class="rc-ship">
            <div class="rc-ship-title">收货信息 · SHIP TO</div>
            <label class="rc-field">
                <span>收货地址</span>
                <input type="text" id="rcAddress" maxlength="255" placeholder="省市区 + 街道门牌号">
            </label>
            <label class="rc-field">
                <span>联系电话</span>
                <input type="text" id="rcPhone" maxlength="11" placeholder="11 位手机号">
            </label>
            <div class="rc-err" id="rcErr" role="alert"></div>
        </div>
        <p class="rc-note">以上为商品金额，包邮无运费。确认后将生成待支付订单，可在「订单」页完成模拟支付。</p>
        <div class="rc-actions">
            <button class="f-btn f-btn-outline" type="button" id="rcCancel">返回修改</button>
            <button class="f-btn" type="button" id="rcConfirm">确认下单</button>
        </div>
        <div class="rc-foot">THANK YOU · 逐件验真</div>
    </div>
</div>

<script>
(function () {
  function money(n) { return '¥' + n.toFixed(2); }
  function line(box, name, amount, cls) {
    var row = document.createElement('div');
    row.className = 'rc-line' + (cls ? ' ' + cls : '');
    var a = document.createElement('span');
    a.className = 'rc-name';
    a.textContent = name;
    var b = document.createElement('span');
    b.className = 'rc-amt';
    b.textContent = money(amount);
    row.appendChild(a); row.appendChild(b);
    box.appendChild(row);
  }

  var rows = document.querySelectorAll('.f-table tbody tr');
  var goodsBox = document.getElementById('rcGoods');
  var totalEl = document.getElementById('rcTotal');
  var overlay = document.getElementById('receiptOverlay');
  var form = document.getElementById('checkoutForm');

  function render() {
    goodsBox.textContent = '';
    var total = 0;
    for (var i = 0; i < rows.length; i++) {
      var tr = rows[i];
      if (tr.getAttribute('data-status') !== '1') { continue; }
      var sub = parseFloat(tr.getAttribute('data-subtotal')) || 0;
      line(goodsBox, tr.getAttribute('data-title') + ' ×1', sub);
      total += sub;
    }
    totalEl.textContent = money(total);
  }
  function open() { render(); overlay.classList.add('is-open'); }
  function close() { overlay.classList.remove('is-open'); }

  var openBtn = document.getElementById('openReceipt');
  if (openBtn && !openBtn.disabled) { openBtn.addEventListener('click', open); }
  document.getElementById('rcCancel').addEventListener('click', close);
  overlay.addEventListener('click', function (e) { if (e.target === overlay) { close(); } });
  document.addEventListener('keydown', function (e) { if (e.key === 'Escape') { close(); } });
  var addrInput = document.getElementById('rcAddress');
  var phoneInput = document.getElementById('rcPhone');
  var errBox = document.getElementById('rcErr');
  document.getElementById('rcConfirm').addEventListener('click', function () {
    var addr = (addrInput.value || '').trim();
    var phone = (phoneInput.value || '').trim();
    if (addr.length < 5) {
      errBox.textContent = '请填写完整的收货地址（至少 5 个字）';
      addrInput.focus();
      return;
    }
    if (!/^1[3-9]\d{9}$/.test(phone)) {
      errBox.textContent = '请填写正确的 11 位手机号';
      phoneInput.focus();
      return;
    }
    errBox.textContent = '';
    document.getElementById('receiverAddressInput').value = addr;
    document.getElementById('receiverPhoneInput').value = phone;
    form.submit();
  });
})();
</script>

<jsp:include page="/WEB-INF/views/common/foot.jsp"/>
