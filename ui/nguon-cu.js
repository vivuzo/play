// Mục YouTube còn trong dữ liệu đã lưu: giữ nguyên, không phát. desktop/core/chung.js dùng cùng công thức, sửa cùng nhau
const LINK_YT = /^https?:\/\/([\w-]+\.)*(youtube\.com|youtu\.be|youtube-nocookie\.com)(?=[\/:?#]|$)/i, laChu = v => typeof v === 'string' && (/^(yt|ytm|youtube):/i.test(v) || LINK_YT.test(v));
export const BO_YT = 'Bản này không phát nguồn YouTube.';
/** v: mã bài, link, hoặc cả mục trong hàng đợi. */
export const laYt = v => laChu(v) || !!v && typeof v === 'object' && (laChu(v.id) || laChu(v.url) || laChu(v.link) || Array.isArray(v.nguon) && v.nguon.some((x, i) => laChu(x) || i === 0 && /^(yt|ytm|youtube)(\.|$)/i.test(x) || !!x && typeof x === 'object' && (laChu(x.url) || laChu(x.link))));
