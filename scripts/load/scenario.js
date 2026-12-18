// KubeTravianZ load scenario: homepage + login + village views, the heaviest
// public pages. Run with scripts/load/run-k6.sh.
import http from 'k6/http';
import { check, sleep } from 'k6';

const peak = parseInt(__ENV.PEAK_VUS || '100', 10);
export const options = {
  stages: [
    { duration: '1m', target: Math.round(peak / 5) },
    { duration: '3m', target: peak },
    { duration: '1m', target: 0 },
  ],
};

const BASE = __ENV.BASE_URL || 'http://localhost:8082';

export default function () {
  let res = http.get(`${BASE}/`);
  check(res, { 'home 200': (r) => r.status === 200 });

  res = http.get(`${BASE}/login.php`);
  check(res, { 'login 200': (r) => r.status === 200 });

  res = http.get(`${BASE}/anmelden.php`);
  check(res, { 'register 200': (r) => r.status === 200 });

  sleep(Math.random() * 2 + 0.5);
}
