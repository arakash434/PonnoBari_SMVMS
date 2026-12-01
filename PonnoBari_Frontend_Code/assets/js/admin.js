const $=s=>document.querySelector(s),money=n=>"৳"+Number(n).toLocaleString("en-BD");let products=JSON.parse(localStorage.getItem("pb_products")||"null")||window.PONNOBARI_PRODUCTS,orders=JSON.parse(localStorage.getItem("pb_orders")||"[]");function save(){localStorage.setItem("pb_products",JSON.stringify(products));localStorage.setItem("pb_orders",JSON.stringify(orders))}function msg(s){$("#toast").textContent=s;$("#toast").classList.add("show");setTimeout(()=>$("#toast").classList.remove("show"),2000)}function orderTable(arr){return arr.length?`<table><tr><th>ORDER</th><th>CUSTOMER</th><th>TOTAL</th><th>DATE</th><th>STATUS</th><th>UPDATE</th></tr>${arr.map(o=>`<tr><td>${o.id}</td><td>${o.customer}<br>${o.phone}</td><td>${money(o.total)}</td><td>${new Date(o.date).toLocaleDateString()}</td><td>${o.status}</td><td><select data-status="${o.id}">${["Pending","Processing","Shipped","Delivered","Cancelled"].map(s=>`<option ${s===o.status?"selected":""}>${s}</option>`).join("")}</select></td></tr>`).join("")}</table>`:"<p>No orders yet. Try the storefront checkout to create a demo order.</p>"}function render(){let revenue=orders.reduce((s,o)=>s+Number(o.total||0),0);$("#sProducts").textContent=products.length;$("#sOrders").textContent=orders.length;$("#sRevenue").textContent=money(revenue);$("#sStock").textContent=products.filter(p=>p.stock<5).length;$("#recent").innerHTML=orderTable(orders.slice(0,5));let q=$("#find").value.toLowerCase(),cat=$("#cat").value,ps=products.filter(p=>(cat==="All"||p.category===cat)&&p.name.toLowerCase().includes(q));$("#productTable").innerHTML=`<table><tr><th>PRODUCT</th><th>CATEGORY</th><th>PRICE</th><th>STOCK</th><th>ACTIONS</th></tr>${ps.map(p=>`<tr><td><img src="${p.image}">${p.name}</td><td>${p.category}</td><td>${money(p.price)}</td><td>${p.stock}</td><td><div class="actions"><button data-edit="${p.id}">Edit</button><button class="del" data-del="${p.id}">Delete</button></div></td></tr>`).join("")}</table>`;$("#orderTable").innerHTML=orderTable(orders);$("#stockTable").innerHTML=`<table><tr><th>PRODUCT</th><th>STOCK</th><th>NEW STOCK</th><th></th></tr>${products.map(p=>`<tr><td>${p.name}</td><td>${p.stock}</td><td><input type="number" min="0" value="${p.stock}" id="st${p.id}" style="width:75px"></td><td><button data-stock="${p.id}">Save</button></td></tr>`).join("")}</table>`}function view(v){["dashboard","products","orders","inventory","reports"].forEach(x=>$("#"+x+"View").hidden=x!==v);document.querySelectorAll("[data-view]").forEach(b=>b.classList.toggle("active",b.dataset.view===v));$("#title").textContent={dashboard:"Dashboard overview",products:"Product catalogue",orders:"Customer orders",inventory:"Inventory management",reports:"Business reports"}[v];render();if(v==="reports")renderReport()}function form(p){$("#modal").classList.add("show");$("#pid").value=p?.id||"";$("#name").value=p?.name||"";$("#category").value=p?.category||"Clothes";$("#price").value=p?.price||"";$("#stock").value=p?.stock??10;$("#image").value=p?.image||"";$("#desc").value=p?.description||"";$("#formTitle").textContent=p?"Edit product":"Add product"}document.addEventListener("click",e=>{let v=e.target.closest("[data-view]");if(v)view(v.dataset.view);let ed=e.target.closest("[data-edit]");if(ed)form(products.find(p=>p.id===+ed.dataset.edit));let del=e.target.closest("[data-del]");if(del&&confirm("Delete this product?")){products=products.filter(p=>p.id!==+del.dataset.del);save();render();msg("Product deleted")}let st=e.target.closest("[data-stock]");if(st){products.find(p=>p.id===+st.dataset.stock).stock=Math.max(0,+$("#st"+st.dataset.stock).value);save();render();msg("Stock updated")}});$("#add").onclick=()=>form();$("#close").onclick=()=>$("#modal").classList.remove("show");$("#form").onsubmit=e=>{e.preventDefault();let id=+$("#pid").value||Math.max(0,...products.map(p=>p.id))+1,p={id,name:$("#name").value.trim(),category:$("#category").value,price:+$("#price").value,stock:+$("#stock").value,image:$("#image").value,description:$("#desc").value};let i=products.findIndex(x=>x.id===id);if(i<0)products.push(p);else products[i]=p;save();$("#modal").classList.remove("show");render();msg("Product saved")};$("#find").oninput=render;$("#cat").onchange=render;$("#orderTable").addEventListener("change",e=>{if(e.target.dataset.status){orders.find(o=>o.id===e.target.dataset.status).status=e.target.value;save();render();msg("Order status updated")}});$("#csv").onclick=()=>{let rows=[["Order","Customer","Phone","Total","Status","Date"],...orders.map(o=>[o.id,o.customer,o.phone,o.total,o.status,o.date])];let a=document.createElement("a");a.href=URL.createObjectURL(new Blob([rows.map(r=>r.join(",")).join("\\n")],{type:"text/csv"}));a.download="ponnobari-orders.csv";a.click()};$("#reset").onclick=()=>{if(confirm("Reset browser demo data?")){localStorage.removeItem("pb_products");localStorage.removeItem("pb_orders");localStorage.removeItem("pb_cart");products=window.PONNOBARI_PRODUCTS;orders=[];render();msg("Demo data reset")}};view("dashboard");

// Reports: calculated from the demo order and product data stored in this browser.
function filteredReportOrders(){
 const range=$("#reportRange").value;
 if(range==="all") return orders;
 const cutoff=Date.now()-Number(range)*86400000;
 return orders.filter(o=>new Date(o.date).getTime()>=cutoff);
}
function renderReport(){
 const arr=filteredReportOrders(),sales=arr.reduce((n,o)=>n+Number(o.total||0),0);
 const delivered=arr.filter(o=>String(o.status).toLowerCase()==="delivered").length;
 $("#rSales").textContent=money(sales);
 $("#rOrders").textContent=arr.length;
 $("#rAverage").textContent=money(arr.length?sales/arr.length:0);
 $("#rDelivered").textContent=delivered;
 const days=Array.from({length:7},(_,i)=>{const d=new Date();d.setHours(0,0,0,0);d.setDate(d.getDate()-(6-i));return d;});
 const daily=days.map(d=>({d,total:arr.filter(o=>{const x=new Date(o.date);return x.toDateString()===d.toDateString()}).reduce((n,o)=>n+Number(o.total||0),0)}));
 const max=Math.max(1,...daily.map(x=>x.total));
 $("#salesChart").innerHTML=daily.map(x=>`<div class="sales-day"><em>${x.total?money(x.total):""}</em><div class="sales-bar" title="${money(x.total)}" style="height:${Math.max(3,x.total/max*78)}%"></div><small>${x.d.toLocaleDateString("en",{weekday:"short"})}</small></div>`).join("");
 const statuses=["Pending","Processing","Shipped","Delivered","Cancelled"];
 $("#statusReport").innerHTML=statuses.map(s=>{const n=arr.filter(o=>String(o.status).toLowerCase()===s.toLowerCase()).length;return `<div class="status-row"><span>${s}</span><span class="status-pill">${n}</span></div>`}).join("");
 const top=[...products].sort((a,b)=>(Number(b.price)*Number(b.stock))-(Number(a.price)*Number(a.stock))).slice(0,8);
 $("#productReport").innerHTML=top.length?`<table><tr><th>PRODUCT</th><th>PRICE</th><th>STOCK</th><th>STOCK VALUE</th></tr>${top.map(p=>`<tr><td>${p.name}</td><td>${money(p.price)}</td><td>${p.stock}</td><td>${money(Number(p.price)*Number(p.stock))}</td></tr>`).join("")}</table>`:"<p>No products available.</p>";
}
$("#reportRange").addEventListener("change",renderReport);
$("#exportReport").addEventListener("click",()=>{
 const arr=filteredReportOrders(),rows=[["Order ID","Customer","Phone","Total BDT","Status","Date"],...arr.map(o=>[o.id,o.customer,o.phone,o.total,o.status,o.date])];
 const csv=rows.map(row=>row.map(v=>`"${String(v??"").replace(/"/g,'""')}"`).join(",")).join("\r\n");
 const url=URL.createObjectURL(new Blob([csv],{type:"text/csv;charset=utf-8"}));
 const a=document.createElement("a");a.href=url;a.download="ponnobari-business-report.csv";a.click();URL.revokeObjectURL(url);msg("Report downloaded");
});
// Theme preference is remembered on this device.
const themeButton=$("#themeToggle");
function applyTheme(mode){
 const dark=mode==="dark";document.body.classList.toggle("dark",dark);
 themeButton.querySelector(".theme-icon").textContent=dark?"☀":"☾";
 themeButton.querySelector(".theme-label").textContent=dark?"Light mode":"Dark mode";
 themeButton.setAttribute("aria-label",dark?"Switch to light mode":"Switch to dark mode");
}
applyTheme(localStorage.getItem("pb_theme")||"light");
themeButton.addEventListener("click",()=>{
 const next=document.body.classList.contains("dark")?"light":"dark";
 localStorage.setItem("pb_theme",next);applyTheme(next);
});
