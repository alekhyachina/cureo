import heart from '../assets/heart.png';
import blood from '../assets/blood.png';
import lungs from '../assets/lungs.png';

const ICONS = { heart, blood, lungs };

export default function DiseaseIcon({ icon, ...props }) {
  return <img src={ICONS[icon]} alt="" {...props} />;
}
