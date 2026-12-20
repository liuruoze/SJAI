export const SITE = {
  name: 'SJAI',
  fullName: 'SJAI 人工智能研究小组',
  enName: 'Super Joint Artificial Intelligence',
  org: '三江学院 计算机科学与工程学院',
  tagline: '面向本科生的 AI 学术训练平台',
  description: '把研究型大学的研究生组会制度移植到本科阶段。机器学习与深度学习、强化学习与智能决策、多智能体协同、游戏 AI。',
};

// 邮箱拆分存储，防止爬虫抓取；运行时由 JS 拼接 + 点击复制
// 主报名邮箱 -> ['liuruoze', '163.com']；校园邮箱 -> ['liuruoze', 'sju.edu.cn']
export const EMAILS = [
  { user: 'liuruoze', domain: '163.com', label: '主报名邮箱' },
  { user: 'liuruoze', domain: 'sju.edu.cn', label: '校园邮箱' },
];

export const PROMISES = [
  { no: '01', title: '全程不收费', desc: '指导与训练不收取任何费用。' },
  { no: '02', title: '不承诺结果', desc: '提供训练、资源与推荐，但不承诺升学就业结果。' },
  { no: '03', title: '如实告知', desc: '招新信息、选拔标准、培养要求均据实说明。' },
  { no: '04', title: '不区别对待', desc: '不以家庭经济状况、生源地、既往成绩排名区别依据。' },
];

export const DIRECTIONS = [
  { code: 'ML/DL', name: '机器学习与深度学习', desc: '从基础模型到训练方法，建立系统的学习理论框架。' },
  { code: 'RL', name: '强化学习与智能决策', desc: '在交互环境中学习最优策略，聚焦算法原理与实验验证。' },
  { code: 'MARL', name: '多智能体协同', desc: '研究多个智能体之间的协作、竞争与博弈机制。' },
  { code: 'GAME AI', name: '游戏 AI', desc: '以复杂游戏环境为试验场，探索决策智能的边界。' },
];

export const NAV = [
  { href: '/', label: '首页' },
  { href: '/about', label: '关于与导师' },
  { href: '/program', label: '培养体系' },
  { href: '/achievements', label: '研究成果' },
  { href: '/reports', label: '报告库' },
  { href: '/charter', label: '公开章程' },
  { href: '/join', label: '加入我们' },
];
