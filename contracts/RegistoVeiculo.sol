
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import "@openzeppelin/contracts/access/AccessControl.sol";



contract VeiculoRegisto is AccessControl {
    //Estrutura do veiculo
    struct veiculo {
        uint256 vID;
        address owner;
        uint256 dataRegisto;
        uint32 modeloID;
        uint32 marcaID;
        bool ativo;
        uint256 km;
        uint256 dataRegIns;
        uint256 dataFimIns;
    }

    // Lista de veiculos
    mapping(uint256=> veiculo) private veiculos;
    
    //Permitir comunicar off-chain o que aconteceu no contrato
    event veiculoRegistado(uint256 indexed id, address owner);
    event veiculoTranferido(uint256 indexed id, address oldOwner, address newOwner);
    event inspecaoRegis(uint256 indexed vid, uint256 km, address indexed utilizador);
    event roleAtribuido(bytes32 indexed role, address utilizador);

    //roles que definem as permições de cada utilizador 
    bytes32 public constant REGISTO_ROLE = keccak256("REGISTO_ROLE");
    bytes32 public constant CENTRO_ROLE = keccak256("CENTRO_ROLE");
    bytes32 public constant CONSULTA_ROLE = keccak256("CONSULTA_ROLE");

    constructor() {
            //o deployer do contrato é por defeito o admin e tem permissão de registo e consulta
            //registo central é o responsavel pelo contrato
            _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
            _grantRole(REGISTO_ROLE, msg.sender);
            addConsultaIn(msg.sender);
    }
    
    //função para atribuir o role de Registro
    function addRegisto(address addr) external onlyRole(DEFAULT_ADMIN_ROLE){
        _grantRole(REGISTO_ROLE, addr);
        addConsultaIn(addr);
    }
    //função para atribuir o role de Administrador
    function addAdmin(address addr) external onlyRole(DEFAULT_ADMIN_ROLE){
        _grantRole(DEFAULT_ADMIN_ROLE, addr);
        addConsultaIn(addr);
    }
    
    //função para atribuir o role de centro de inspeção
    function addCentro(address addr) external onlyRole(DEFAULT_ADMIN_ROLE){
        _grantRole(CENTRO_ROLE, addr);
        addConsultaIn(addr);
    }
    //função para atribuir o role de consulta externo
    function addConsulta(address addr) external onlyRole(DEFAULT_ADMIN_ROLE){
        _grantRole(CONSULTA_ROLE, addr);
    }
    //função para atribuir o role de consulta interno
    function addConsultaIn(address addr) internal{
        _grantRole(CONSULTA_ROLE, addr);
    }



    //função para registar o veiculo 
    function registarVeiculo(
        uint256 id,
        uint32 modeloID,
        uint32 marcaID,
        address addr
    ) external onlyRole(REGISTO_ROLE){
        require(veiculos[id].vID != id , "veiculo ja existe");

        veiculos[id] = veiculo({
            vID: id,
            owner: addr,
            dataRegisto: block.timestamp,
            modeloID: modeloID,
            marcaID: marcaID,
            ativo: true,
            km: 0,
            dataRegIns:0,
            dataFimIns:0
        });

        emit veiculoRegistado(id, msg.sender);
    }
    //função para tranferir o veiculo de dono
    function tranferirVeiculo(uint256 id, address newOwner) external {
       //storage indica que vai utilizar os dados guardados no contrato
        veiculo storage v = veiculos[id];

        require(v.ativo, "Veiculo invalido");
        require(v.owner==msg.sender, "Owner invalido");
       
        address oldOwner = v.owner;
        v.owner = newOwner;

        emit veiculoTranferido(id, oldOwner, newOwner);
    }

    //função para verificar se o carro esta ativo
    /*
    function veiculoAtivo(uint256 id) external view returns (bool) {
        return veiculos[id].ativo;
    }
*/
    //função para obter os dados de 1 veiculo
    function getVeiculo(uint256 id) external onlyRole(CONSULTA_ROLE) view returns (
        uint256 dataRegisto,
        uint32 modeloID,
        uint32 marcaID,
        bool ativo,
        uint256 dataRegIns,
        uint256 dataFimIns,
        uint256 km
        )
    {
        //memory cópia temporária
        veiculo memory v = veiculos[id];
        require(v.ativo, "veiculo Invalido");

        return (
            v.dataRegisto,
            v.modeloID,
            v.marcaID,
            v.ativo,
            v.dataRegIns,
            v.dataFimIns,
            v.km
        );
    }
    //função para inserir a inspeção
    function addInspecao(
        uint256 vID,
        uint256 km,
        uint32 tipoIns
    ) external onlyRole(CENTRO_ROLE){
        
        veiculo storage v = veiculos[vID];
        require(v.ativo, "veiculo Invalido");
        require(v.km <= km, "quilometragem Invalido");
         uint256 dataValidade;
        //Tipo de Inspeção 1 inspeção com sucesso 
        //Tipo de Inspeção 2 inspeção validada temporaria
        if(tipoIns==1){
            dataValidade = block.timestamp + 365 days;
        }else{
            //tempo necessario para resolver os problemas
            dataValidade = block.timestamp + 90 days;
        }
        v.km = km;
        v.dataRegIns = block.timestamp;
        v.dataFimIns = dataValidade;
        //v.centroIns = msg.sender;
        

        emit inspecaoRegis(vID, km, msg.sender);
    }
   
}
