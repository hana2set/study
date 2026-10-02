## 자주 사용하는 설정

### Auto import
* 설정(Ctrl + Alt + s) - Editor - General - Auto Import

![image](https://github.com/hana2set/study/assets/97689567/c5f15c03-bc5f-48bd-ad30-3cac1789225c)

### 마우스 휠로 폰트크기
![image](https://github.com/hana2set/study/assets/97689567/4cb472aa-273a-4569-8ef5-9e319b50cef7)


### 한글 인코딩 문제

* 콘솔깨짐
  * https://www.lesstif.com/java/intellij-file-console-encoding-121012310.html
  * -Dconsole.encoding=UTF-8 로 해결
* properties 파일 깨짐 <br>
  * 설정 - File Encodings - IOS-8859-1을 UTF-8로 변경 + transparent native-to-ascii conversion 체크
    ![image](https://github.com/hana2set/study/assets/97689567/a0220b50-7d3d-464e-9f7e-ed34e74cd4ac)


### usages 표시
![image](https://github.com/hana2set/study/assets/97689567/4e4b0a5f-ae0a-4c7d-94dc-9f42cb1dc9c9)


### 저장 시 리포맷팅
![image](https://github.com/hana2set/study/assets/97689567/89bfcdf4-26e0-4e3d-86b4-33ca31b3885a)


### serialVersionUID 추가
![image](https://github.com/hana2set/study/assets/97689567/d218b039-110e-4881-8c17-7b9cd3810f58)



### git 커밋 사용자 변경 (IDE에서만)
```
git config --local user.name "hana2set"
git config --local user.email "devkim4251@gmail.com"
```

### git update 기본값을 rebase로 설정

<img width="982" height="727" alt="Image" src="https://github.com/user-attachments/assets/ac801bb1-64db-472c-99e8-dc83e8c91b99" />

- update method 확인