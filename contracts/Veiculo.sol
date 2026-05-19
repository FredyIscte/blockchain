
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import "./Acidente.sol";
import "./MyAccessManager.sol";
import "@openzeppelin/contracts/access/Ownable.sol";



contract VeiculoContract is Ownable{
    //Estrutura do veiculo
    struct Veiculo {
        uint256 vID;
        uint256 dataRegisto;
        uint32 modeloID;
        uint32 marcaID;
        bool ativo;
        uint256 km;
        uint256 dataRegIns;
        uint256 dataFimIns;
        uint256 sinistrosCount;
    }

    Veiculo private veiculoInfo;
    MyAccessManager private accessManager;
    mapping(uint256=> SinistroContract) private sinistros;
    mapping(address => uint256) private acessoConsulta;
    
    //Permitir comunicar off-chain o que aconteceu no contrato
    event veiculoTranferido(uint256 indexed id, address oldOwner, address newOwner);
    event inspecaoRegis(uint256 indexed vid, uint256 km, address indexed utilizador);
    event roleAtribuido(bytes32 indexed role, address utilizador);
    event sinistroRegi(uint256 indexed idSinistro, uint256 indexed idVeiculo, address sinistro);

    constructor(uint256 _id, uint32 _modeloID, uint32 _marcaID, address _owner, MyAccessManager _accessManager) Ownable(_owner) {
            veiculoInfo = Veiculo({
            vID: _id,
            dataRegisto: block.timestamp,
            modeloID: _modeloID,
            marcaID: _marcaID,
            ativo: true,
            km: 0,
            dataRegIns: 0,
            dataFimIns: 0,
            sinistrosCount: 0
        });

        accessManager = _accessManager;
    }
    

    
    //função para atribuir o role de consulta externo
    function addConsulta(address addr) external onlyOwner{
        acessoConsulta[addr] = block.timestamp + 2 days;
 
    }
    /*
    //função para tranferir o veiculo de dono
    function tranferirVeiculo(address newOwner) external onlyOwner{
       //storage indica que vai utilizar os dados guardados no contrato
        
        require(veiculoInfo.ativo, "Veiculo invalido");
        transferOwnership(newOwner);
       
        
    }*/

    //função para obter os dados de 1 veiculo
    function getVeiculo() external view returns (
        uint256 dataRegisto,
        uint32 modeloID,
        uint32 marcaID,
        bool ativo,
        uint256 dataRegIns,
        uint256 dataFimIns,
        uint256 km,
        uint256 sinistrosCount
        )
    {

        require(acessoConsulta[msg.sender] >= block.timestamp ||
                accessManager.hasRoleExternal(accessManager.CONSULTA_ROLE(), msg.sender) ||
                owner() == msg.sender, "utilizador Invalido");

        return (
            veiculoInfo.dataRegisto,
            veiculoInfo.modeloID,
            veiculoInfo.marcaID,
            veiculoInfo.ativo,
            veiculoInfo.dataRegIns,
            veiculoInfo.dataFimIns,
            veiculoInfo.km,
            veiculoInfo.sinistrosCount
        );
    }


    //função para inserir a inspeção
    function addInspecao( uint256 km, uint32 resultado ) external{
        
        require(accessManager.hasRoleExternal(accessManager.INSPECAO_ROLE(), msg.sender) , "utilizador Invalido");
        //validação que o veiculo esta ativo
        //validação que os quilometros atuais são maiores que o anterior
        require(veiculoInfo.ativo, "Veiculo Invalido");
        require(veiculoInfo.km <= km, "Quilometros Invalidos");
        //proxima inspeção depende do resultado
        uint256 dataValidade;
        //Resultado 1 inspeção com sucesso 
        //Resultado 2 inspeção validada temporaria
        if(resultado==1){
            dataValidade = block.timestamp + 365 days;
        }else{
            //tempo necessario para resolver os problemas
            dataValidade = block.timestamp + 90 days;
        }
        veiculoInfo.km = km;
        veiculoInfo.dataRegIns = block.timestamp;
        veiculoInfo.dataFimIns = dataValidade;
        

        emit inspecaoRegis(veiculoInfo.vID, km, msg.sender);
    }

    function addSinistro(SinistroContract sinistro) external{
        require(accessManager.hasRoleExternal(accessManager.FACTORY_ROLE(), msg.sender) , "utilizador Invalido");
        
        veiculoInfo.sinistrosCount++;
        sinistros[veiculoInfo.sinistrosCount] = sinistro;
        emit sinistroRegi(veiculoInfo.sinistrosCount, veiculoInfo.vID, address(sinistro));
    }

    function getSinistro(uint256 id) external view returns (
        uint256 dataSinistro,
        uint32 tipo,
        uint32 danos,
        address seguradora
        )
    {

        require(acessoConsulta[msg.sender] >= block.timestamp ||
                accessManager.hasRoleExternal(accessManager.CONSULTA_ROLE(), msg.sender) ||
                owner() == msg.sender, "utilizador Invalido");

        return (sinistros[id].getSinistro());
        
    }
        
}
